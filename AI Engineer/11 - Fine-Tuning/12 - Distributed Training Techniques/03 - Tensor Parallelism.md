# Tensor Parallelism

*AI Engineer › Fine-Tuning › Distributed Training Techniques* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/tensor-parallelism

The previous lesson covered model parallelism splitting whole layers across GPUs. This lesson covers tensor parallelism a finer-grained approach that splits the massive weight matrix inside a single layer across multiple GPUs.

![A single massive weight matrix split into column or row chunks each GPU computing its own chunk in parallel](../images/tensor-parallelism/1785865872774-663920259.png)

*This is what tensor parallelism does: it splits one huge weight matrix into chunks letting multiple GPUs compute their pieces simultaneously.*

---

## 1. Introduction

### 1.1 What is it?

Tensor parallelism is intra layer model parallelism. Instead of giving each GPU different layers it splits the weight matrices inside every layer across GPUs. All GPUs work on the same layer at the same time. Each computes part of the result and they combine the parts with a collective operation such as all-reduce.

The design used today comes from NVIDIA's 2019 Megatron-LM paper. It splits the transformer's MLP and attention blocks so that each block needs only one all-reduce in the forward pass and one in the backward pass.

### 1.2 Why does it exist?

Naive model parallelism from the previous lesson lets a big model fit but leaves most GPUs idle. Tensor parallelism splits every layer so all GPUs are busy all the time. Each GPU stores only a fraction of every weight matrix. Memory per GPU drops and each layer runs faster because the matrix multiplications are shared.

This also matters for inference. Serving a 70B model on 4 GPUs with tensor parallelism cuts the time per generated token because each GPU does a quarter of every layer's maths.

### 1.3 Why should you learn it?

Almost every large model training run and every multi GPU inference server uses tensor parallelism. When you run vLLM with tensor-parallel-size 4 or read a training config with TP=8 this is what it means. Knowing how the split works explains why TP size must divide the number of attention heads and why TP stays inside one node.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A wedding caterer has to make 2000 rotis. Instead of one cook making all of them while others wait for their turn the dough is divided among 4 cooks who roll and cook at the same time. At the end the rotis are gathered into one basket. Each cook handles part of the same job at the same moment. That basket gathering step is the all-reduce.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A Noida team serves a 70B chat model. On one 80 GB GPU it does not fit even in bf16. Split by layers across 4 GPUs it fits but each token passes through the GPUs one after another so replies are slow. With tensor parallelism over 4 NVLink connected GPUs every GPU works on every layer at once. The time per token drops by roughly 3 times.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The previous lesson split whole layers between GPUs and showed that only one GPU works at a time. Tensor parallelism goes one level deeper and splits the matrices inside each layer. This keeps every GPU busy at the cost of much more frequent communication.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Tensor parallelism (TP) | Splitting the weight matrices of each layer across GPUs that work on the same layer together |
| Column parallel linear | The weight is split along its output features. Each GPU produces a slice of the output features |
| Row parallel linear | The weight is split along its input features. Each GPU produces a partial sum of the full output |
| All-reduce | Adds the partial results from all GPUs and gives every GPU the total |
| TP size or degree | How many GPUs share each layer. Usually 2 4 or 8 inside one node |
| Sequence parallelism | An add on that splits LayerNorm and dropout work along the sequence to save more activation memory |

### 3.2 Fundamental principles

A transformer MLP is two linear layers with a GELU between them. Megatron splits the first layer by columns. Each GPU computes a slice of the hidden features in full so it can apply GELU locally with no communication. The second layer is split by rows. Each GPU multiplies its hidden slice by its rows and gets a partial sum of the output. One all-reduce adds the partial sums.

The order matters. If the first layer were split by rows each GPU would hold only a partial sum before GELU. GELU of a sum is not the sum of GELUs so the result would be wrong unless the GPUs communicate before the activation. Attention is split the same way. Each GPU takes a group of attention heads then the output projection is row parallel with one all-reduce.

![Model parallelism splitting whole layers between GPUs compared with tensor parallelism splitting a single layer's matrix itself](../images/tensor-parallelism/1785865874728-820236390.png)

*This comparison is why tensor parallelism and model parallelism are often combined together for the largest models.*

### 3.3 Important components

- Column parallel layers hold a slice of output features. In attention these are the query key and value projections split by heads.
- Row parallel layers hold a slice of input features and produce partial sums.
- All-reduce combines partial sums once after attention and once after the MLP in the forward pass and the same again in the backward pass.
- Fast interconnect such as NVLink is needed because these all-reduces happen inside every layer for every micro batch.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Every GPU in the TP group receives the same input activations.
> - Each GPU multiplies by its column slice of the first weight and applies the activation function locally.
> - Each GPU multiplies by its row slice of the second weight producing a partial output.
> - An all-reduce adds the partial outputs so every GPU has the full layer output.
> - The next layer starts with the same full input on every GPU.

### 4.2 Internal processing

This single process script checks the Megatron MLP split with 2 simulated GPUs. It also shows what goes wrong if the first layer is split the other way.

```python
import torch
import torch.nn.functional as F

torch.manual_seed(0)
hidden, ffn, tp = 8, 32, 2
x = torch.randn(4, hidden)
w1 = torch.randn(ffn, hidden)
w2 = torch.randn(hidden, ffn)

full = F.gelu(x @ w1.T) @ w2.T

w1_shards = w1.chunk(tp, dim=0)
w2_shards = w2.chunk(tp, dim=1)
partials = []
for rank in range(tp):
    h = F.gelu(x @ w1_shards[rank].T)
    partials.append(h @ w2_shards[rank].T)
tensor_parallel = sum(partials)

w1_row_shards = w1.chunk(tp, dim=1)
x_shards = x.chunk(tp, dim=1)
wrong = sum(F.gelu(x_shards[r] @ w1_row_shards[r].T) for r in range(tp)) @ w2.T

print("each GPU holds", w1_shards[0].numel() + w2_shards[0].numel(), "of", w1.numel() + w2.numel(), "MLP weights")
print("column then row split matches full MLP:", torch.allclose(full, tensor_parallel, atol=1e-5))
print("GELU applied to partial sums matches:", torch.allclose(full, wrong, atol=1e-5))

# Output:
# each GPU holds 256 of 512 MLP weights
# column then row split matches full MLP: True
# GELU applied to partial sums matches: False
```

Each simulated GPU holds half the MLP weights and the column then row split gives exactly the full result. Applying GELU to partial sums gives a wrong answer which is why the first layer must be column parallel.

![A large weight matrix split into chunks across GPUs each computing its chunk of the matrix multiply results combined into the full output](../images/tensor-parallelism/1785865876418-35173946.png)

*This flow is how tensor parallelism lets multiple GPUs jointly compute what would otherwise be one massive slow operation on a single GPU.*

### 4.3 Data flow

In the forward pass each transformer layer does two all-reduces of size batch × sequence × hidden. The backward pass does two more. These happen on the critical path so compute waits for them. On NVLink inside a node this costs a small fraction of step time. Across nodes over a slower network it can dominate. This is why TP size is usually at most the number of GPUs in one node which is 8 on most servers.

![Tensor parallelism letting multiple GPUs work on one huge layer together reducing idle time from sequential model parallelism](../images/tensor-parallelism/1785865878129-484839755.png)

*This is why tensor parallelism is often combined with model parallelism addressing a different bottleneck within each individual layer.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A node with 8 GPUs runs TP size 8. Every transformer layer exists on all 8 GPUs but each holds one eighth of its weights and one eighth of its attention heads. After the attention block and after the MLP block an all-reduce over NVLink combines the partial results. The output is the same as one huge GPU would compute.

![One extremely large transformer layer with weight matrix split across GPUs computing chunks simultaneously combined output matching full computation](../images/tensor-parallelism/1785865879697-597754469.png)

*This end-to-end view is how tensor parallelism lets the largest individual layers run efficiently across multiple GPUs at once.*

### 5.2 Component interaction

- It builds on model parallelism from the previous lesson. That split layers between GPUs while this splits the inside of each layer.
- It uses the attention mechanism from earlier in the course. Heads are natural units to split so the number of heads must be divisible by the TP size.
- The next lesson covers pipeline parallelism which splits layer groups across nodes and is usually combined with TP inside each node.
- Data parallelism or FSDP is added on top to scale to more GPUs.

### 5.3 Scalability considerations

TP scales well up to the size of an NVLink domain. Beyond that every layer waits on slow network links. Each GPU's matrix slices also get small at large TP sizes so the GPU works less efficiently. Large runs therefore cap TP at 8 or so and scale further with pipeline and data parallelism.

### 5.4 Where it fits in production

For training large models TP is used inside each node. For inference servers such as vLLM SGLang and TensorRT-LLM TP is the standard way to spread a model over the GPUs of one machine to cut memory and latency.

---

## 6. Examples

### 6.1 Beginner example

The script in section 4.2 is the beginner example. Change tp to 4 and confirm the result still matches. Then change ffn to a number not divisible by 4 and see why real systems need dimensions that divide evenly.

### 6.2 Intermediate example

PyTorch has a native tensor parallel API built on DTensor. This script runs it with 2 processes on a CPU with the gloo backend. On GPUs you would use "cuda" and NCCL instead.

```python
import os
import torch
import torch.distributed as dist
import torch.multiprocessing as mp
import torch.nn as nn
from torch.distributed.device_mesh import init_device_mesh
from torch.distributed.tensor.parallel import ColwiseParallel, RowwiseParallel, parallelize_module

class MLP(nn.Module):
    def __init__(self, hidden=16, ffn=64):
        super().__init__()
        self.up = nn.Linear(hidden, ffn)
        self.act = nn.GELU()
        self.down = nn.Linear(ffn, hidden)

    def forward(self, x):
        return self.down(self.act(self.up(x)))

def run(rank, world_size):
    os.environ["MASTER_ADDR"] = "127.0.0.1"
    os.environ["MASTER_PORT"] = "29513"
    dist.init_process_group("gloo", rank=rank, world_size=world_size)
    mesh = init_device_mesh("cpu", (world_size,))

    torch.manual_seed(0)
    model = MLP()
    reference = MLP()
    reference.load_state_dict(model.state_dict())

    model = parallelize_module(model, mesh, {"up": ColwiseParallel(), "down": RowwiseParallel()})

    torch.manual_seed(1)
    x = torch.randn(4, 16)
    out = model(x)
    same = torch.allclose(out, reference(x), atol=1e-5)
    if rank == 0:
        local_up = model.up.weight.to_local().shape
        print("up weight shard on rank 0:", tuple(local_up), "of", (64, 16))
        print("matches single device MLP:", same)
    dist.destroy_process_group()

if __name__ == "__main__":
    mp.spawn(run, args=(2,), nprocs=2)

# Output:
# up weight shard on rank 0: (32, 16) of (64, 16)
# matches single device MLP: True
```

ColwiseParallel splits the up projection by output features and RowwiseParallel splits the down projection by input features and adds the all-reduce. Rank 0 holds 32 of the 64 rows of the up weight.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> To serve a 70B model on one machine with 4 GPUs a team starts vLLM with a tensor parallel size of 4. vLLM shards every layer's weights across the 4 GPUs and handles the all-reduces.

```bash
vllm serve meta-llama/Llama-3.3-70B-Instruct --tensor-parallel-size 4
```

---

## 7. Code Implementation

### 7.1 Complete implementation

The old example only showed a column split. This complete version implements a tensor parallel MLP block with both column and row parallel layers. It simulates the all-reduce with a sum and checks forward outputs and gradients against the unsplit layer.

```python
import torch
import torch.nn.functional as F

def all_reduce(partials):
    total = sum(partials)
    return [total for _ in partials]

class TensorParallelMLP:
    def __init__(self, w1, w2, tp):
        self.w1_shards = [s.detach().clone().requires_grad_() for s in w1.chunk(tp, dim=0)]
        self.w2_shards = [s.detach().clone().requires_grad_() for s in w2.chunk(tp, dim=1)]

    def forward(self, x):
        partials = []
        for w1_s, w2_s in zip(self.w1_shards, self.w2_shards):
            h = F.gelu(x @ w1_s.T)
            partials.append(h @ w2_s.T)
        return all_reduce(partials)[0]

if __name__ == "__main__":
    torch.manual_seed(0)
    hidden, ffn, tp = 16, 64, 4
    x = torch.randn(8, hidden)
    w1 = torch.randn(ffn, hidden, requires_grad=True)
    w2 = torch.randn(hidden, ffn, requires_grad=True)

    full_out = F.gelu(x @ w1.T) @ w2.T
    full_out.sum().backward()

    tp_mlp = TensorParallelMLP(w1, w2, tp)
    tp_out = tp_mlp.forward(x)
    tp_out.sum().backward()

    grad_match = torch.allclose(torch.cat([s.grad for s in tp_mlp.w1_shards], dim=0), w1.grad, atol=1e-4)
    print("tp size:", tp, "| w1 shard shape:", tuple(tp_mlp.w1_shards[0].shape))
    print("forward matches:", torch.allclose(full_out, tp_out, atol=1e-4))
    print("gradients match:", grad_match)

# Output:
# tp size: 4 | w1 shard shape: (16, 16)
# forward matches: True
# gradients match: True
```

### 7.2 Code explanation

- The first weight is chunked along dim 0 which is its output features. That is the column parallel split.
- The second weight is chunked along dim 1 which is its input features. That is the row parallel split.
- all_reduce adds the partial outputs. In a real job this is one NCCL all-reduce across the TP group.
- Gradients of the shards joined together equal the gradient of the full weight so training is unchanged.

### 7.3 Best coding practices

- Use Megatron-LM PyTorch's parallelize_module or your inference engine's TP option instead of writing shard logic by hand.
- Keep the TP group inside one node with NVLink. Use pipeline or data parallelism across nodes.
- Pick a TP size that divides the number of attention heads and key value heads and the MLP size.
- Seed random number generators carefully. Dropout inside TP regions needs different seeds per rank while replicated parts need the same seed. Megatron handles this for you.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Megatron-LM and Megatron Core from NVIDIA which implement column and row parallel layers for transformers.
- PyTorch torch.distributed.tensor.parallel with ColwiseParallel RowwiseParallel and DTensor.
- DeepSpeed which supports tensor parallelism for training and inference and works with Megatron.
- vLLM SGLang and TensorRT-LLM which use tensor parallelism for multi GPU inference.

### 8.2 Frameworks

NVIDIA NeMo and PyTorch TorchTitan combine TP with pipeline and data parallelism through configuration. In JAX you get tensor parallelism by annotating how each weight array is sharded across a device mesh.

### 8.3 Tools

nvidia-smi topo -m shows whether GPUs are connected by NVLink or only PCIe. NCCL tests such as all_reduce_perf measure real all-reduce bandwidth. The PyTorch profiler shows how much of each step is spent in NCCL calls.

### 8.4 When to use each

| Situation | Choice |
|---|---|
| Model fits on one GPU | No TP. Use data parallelism |
| Model does not fit on one GPU and GPUs share NVLink | TP inside the node |
| Need to scale beyond one node | TP inside nodes plus pipeline or data parallelism across nodes |
| Multi GPU inference with low latency | TP in the inference engine |
| GPUs only connected by PCIe | Prefer pipeline parallelism or FSDP over large TP sizes |

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Every GPU works on every layer at once so there is no idle bubble like naive model parallelism.
- Weights optimizer states and many activations are split so memory per GPU drops.
- Lower latency per token for inference because each GPU does part of every matrix multiply.
- Results match single GPU maths exactly.

### 9.2 Drawbacks

- Needs an all-reduce inside every layer so it depends on very fast interconnects.
- Efficiency drops at large TP sizes because each GPU's matrix slices become small.
- Model dimensions and head counts must divide evenly by the TP size.
- More complex code and checkpoints that are sharded by TP rank.

### 9.3 Trade-offs

TP trades heavy communication for using every GPU at every moment. Inside a node with NVLink that trade is excellent. Across nodes it is usually poor. That is why large systems combine it with pipeline and data parallelism.

### 9.4 Common mistakes

- Running TP across nodes over ordinary Ethernet so all-reduce time dominates.
- Choosing a TP size that does not divide the number of key value heads in grouped query attention models.
- Loading a TP sharded checkpoint with a different TP size without converting it first.
- Using TP when the model already fits on one GPU. Data parallelism would be simpler and faster.

---

## 10. Best Practices

### 10.1 Industry standards

Large training runs typically use TP of 4 or 8 inside each node. Megatron's 2022 work added sequence parallelism on top of TP to cut activation memory further.

### 10.2 Optimization techniques

Combine TP with sequence parallelism and overlap TP communication with compute where the framework supports it. Use bf16 so the tensors sent in all-reduce are half the size.

### 10.3 Performance recommendations

Benchmark TP sizes 2 4 and 8 for your model. Measure tokens per second per GPU. Pick the smallest TP size that fits memory because each step up adds communication.

---

## 11. Real Company Usage

### 11.1 Google

Google's Mesh TensorFlow and later JAX sharding let researchers split weight tensors across TPU chips. This is tensor parallelism described as sharding along named mesh axes.

### 11.2 NVIDIA

NVIDIA's 2019 Megatron-LM paper introduced the column and row parallel transformer split used today. Megatron Core and NeMo are NVIDIA's libraries for it.

### 11.3 Meta

Meta's Llama 3 paper lists tensor parallelism inside nodes as one of four parallelism dimensions used to train the 405B model. PyTorch from Meta ships a native tensor parallel API.

### 11.4 vLLM

The vLLM serving engine supports a tensor parallel size option that shards a model across GPUs for inference and is widely used to serve large open models.

### 11.5 Amazon

AWS SageMaker's model parallelism library supports tensor parallelism for large transformer training.

### 11.6 Microsoft

Microsoft's DeepSpeed supports tensor parallelism and was combined with Megatron in the Megatron-DeepSpeed project used for the 530B Megatron-Turing NLG model.

### 11.7 Production architecture

A typical large training layout uses TP of 8 inside each node. It adds pipeline parallelism across a few nodes and data parallelism or FSDP across replicas. Inference servers use TP alone on one machine.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a tensor parallel transformer MLP and attention block with PyTorch's parallelize_module and check it against a single device version.

### 12.2 Step-by-step implementation

1. Start from the script in section 6.2.
2. Add an attention block where q k and v projections are ColwiseParallel and the output projection is RowwiseParallel.
3. Run with 2 and 4 processes and check outputs against the unsplit model.
4. Run one backward pass and compare gradients.
5. Try a head count that does not divide by the world size and note the error.

### 12.3 Production-ready approach

In production use Megatron Core TorchTitan or your inference engine. Keep TP inside NVLink connected GPUs. Save checkpoints in a format that can be resharded to a different TP size.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Errors about shapes not divisible by the world size come from head counts or hidden sizes that do not split evenly. Hangs come from one rank skipping a forward call so the all-reduce never completes. Slow training usually means the TP group spans PCIe or nodes.

### 13.2 Debugging techniques

Compare a TP run with a single device run on a tiny model and the same seed. Check that outputs and gradients match. Use NCCL_DEBUG=INFO to see which transport NCCL picked. Profile one step and measure the share of time in all-reduce.

### 13.3 Monitoring

Track tokens per second per GPU and the fraction of step time in NCCL kernels. A high NCCL share means TP is too large for the interconnect.

### 13.4 Logging

Log TP pipeline and data parallel sizes with every run and checkpoint. A checkpoint is only loadable with the same TP layout unless converted.

### 13.5 Security

TP traffic carries activations and gradients that reveal information about the training data. Keep it on a private cluster network. Do not expose the rendezvous port publicly.

### 13.6 Cost optimization

Use the smallest TP size that fits. Spending GPUs on TP beyond what memory needs adds communication and lowers throughput per rupee. For inference compare the latency gain from more TP with the cost of the extra GPUs.

---

## 14. Summary

### 14.1 Key takeaways

- Tensor parallelism splits the weight matrices inside every layer so all GPUs work on the same layer together.
- Megatron's design uses a column parallel layer then a row parallel layer so each block needs one all-reduce per pass.
- It needs fast links and is normally kept inside one node with TP of 8 or less.
- It is used for both large model training and multi GPU inference.

### 14.2 Important points to remember

- Column split first then row split because activation functions cannot be applied to partial sums.
- TP size must divide heads key value heads and MLP size.
- Combine TP inside nodes with pipeline or data parallelism across nodes.
- The next lesson covers pipeline parallelism which removes most of the idle time of layer splitting by using micro batches.

### 14.3 Quick revision

Tensor parallelism splits each layer's weights across GPUs. A column parallel layer followed by a row parallel layer lets each GPU apply activations locally and needs one all-reduce per block. It keeps every GPU busy but needs NVLink class links. The next lesson covers pipeline parallelism which removes most of the idle time of layer splitting by using micro batches.

