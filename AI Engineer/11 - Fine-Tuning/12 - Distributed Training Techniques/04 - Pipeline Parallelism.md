# Pipeline Parallelism

*AI Engineer › Fine-Tuning › Distributed Training Techniques* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/pipeline-parallelism

The previous lesson covered tensor parallelism which splits each layer across GPUs. This lesson covers pipeline parallelism. It keeps the layer by layer split of model parallelism but cuts each batch into micro batches so that different stages can work at the same time.

![A model split into sequential stages multiple batches flowing through overlapping stages GPUs staying busier with less idle time](../images/pipeline-parallelism/1785865962446-697400837.png)

*This is what pipeline parallelism does: it overlaps micro batches across a model's sequential stages keeping GPUs busier than basic model parallelism alone.*

---

## 1. Introduction

### 1.1 What is it?

Pipeline parallelism places groups of consecutive layers called stages on different GPUs just like naive model parallelism. The difference is the schedule. Each training batch is split into several micro batches. As soon as stage 0 finishes micro batch 1 it passes it on and starts micro batch 2. Soon every stage is working on a different micro batch at the same time.

Gradients from all micro batches are added up and the optimizer steps once per batch. So the maths is the same as training on the whole batch at once. Only the order of work changes. This synchronous design was introduced by Google's GPipe in 2019.

### 1.2 Why does it exist?

In naive model parallelism with K stages each GPU is busy only about 1 out of K of the time. Pipeline parallelism fills most of that idle time. It also needs only point to point sends of activations between neighbouring stages. That is far less communication than tensor parallelism so it works well across nodes connected by ordinary data centre networks.

### 1.3 Why should you learn it?

Every very large training run splits the model across nodes with pipeline parallelism. Configs talk about PP size micro batches 1F1B and interleaved schedules. Knowing how the bubble is calculated lets you choose these settings instead of guessing.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A Udupi restaurant kitchen has one person making dosa batter rounds another adding filling and a third plating. If they made one dosa start to finish before beginning the next two people would always be waiting. Instead the first cook starts the next dosa as soon as the previous one moves on. After the first few dosas all three are busy at once. Only the first and last few minutes have someone waiting. Those minutes are the pipeline bubble.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A research lab trains a 30B model across 4 nodes. Tensor parallelism across nodes is too slow on their network. Naive layer splitting leaves 3 of 4 nodes idle at any moment. Pipeline parallelism with 16 micro batches per batch keeps the nodes busy over 80 percent of the time and only sends activations between neighbouring nodes.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Model parallelism two lessons ago showed the idle bubble of layer splitting. Tensor parallelism in the previous lesson avoids it but needs very fast links. Pipeline parallelism fixes the bubble for layer splitting with cheap communication. That makes it the usual choice across nodes.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Pipeline stage | A group of consecutive layers on one GPU or group of GPUs |
| Micro batch | A slice of the training batch that moves through the pipeline as one unit |
| Pipeline bubble | Time when a stage has no micro batch to work on. It happens at the start and end of each batch |
| GPipe schedule | All forward passes of all micro batches first then all backward passes |
| 1F1B schedule | Each stage alternates one forward and one backward once the pipeline is full. It keeps fewer activations in memory |
| Interleaved schedule | Each GPU holds several smaller non adjacent stages called virtual stages which shrinks the bubble |

### 3.2 Fundamental principles

With p stages and m micro batches a GPipe or 1F1B schedule takes m + p − 1 time slots for the forward passes. Each stage is idle for p − 1 of them. So the bubble fraction is (p − 1) / (m + p − 1). More micro batches give a smaller bubble.

Micro batches cannot be made too small though. Each GPU works less efficiently on tiny inputs. GPipe also keeps activations for all m micro batches until their backward passes. The 1F1B schedule fixes the memory part by starting backward passes early so each stage holds at most about p micro batches of activations.

![Basic model parallelism moving one batch through GPUs at a time compared with pipeline parallelism overlapping multiple batches across stages](../images/pipeline-parallelism/1785865964419-838768788.png)

*This comparison is why pipeline parallelism improves GPU utilization compared to basic model parallelism alone.*

### 3.3 Important components

- Stages hold consecutive layers and their weights gradients and optimizer states.
- Micro batches flow through the stages. Their gradients are accumulated before one optimizer step.
- Point to point communication sends activations forward and activation gradients backward between neighbouring stages only.
- The schedule decides the order of forward and backward work on each stage. It controls the bubble and the activation memory.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Split the model into p stages on p GPUs.
> - Split the batch into m micro batches.
> - Stage 0 runs forward on micro batch 0 and sends it to stage 1 then starts micro batch 1.
> - Once the last stage has a micro batch it computes the loss and backward passes flow back through the stages.
> - After all m micro batches are done each stage steps its optimizer once with the accumulated gradients.

### 4.2 Internal processing

This simulator draws a GPipe timeline for 4 stages and 6 micro batches. Each column is one time slot. F rows show forward work and B rows show backward work. It then prints the bubble fraction for different micro batch counts.

```python
def gpipe_timeline(stages, micro_batches):
    steps = micro_batches + stages - 1
    rows = []
    for s in range(stages):
        fwd = ["."] * steps
        bwd = ["."] * steps
        for m in range(micro_batches):
            fwd[s + m] = str(m)
            bwd[(stages - 1 - s) + m] = str(m)
        rows.append(f"stage {s} | F " + "".join(fwd) + " | B " + "".join(bwd))
    return rows

def bubble_fraction(stages, micro_batches):
    return (stages - 1) / (micro_batches + stages - 1)

if __name__ == "__main__":
    print("\n".join(gpipe_timeline(stages=4, micro_batches=6)))
    for m in [1, 4, 8, 16, 32]:
        print(f"4 stages, {m:>2} micro batches: bubble {bubble_fraction(4, m):.0%}")

# Output:
# stage 0 | F 012345... | B ...012345
# stage 1 | F .012345.. | B ..012345.
# stage 2 | F ..012345. | B .012345..
# stage 3 | F ...012345 | B 012345...
# 4 stages,  1 micro batches: bubble 75%
# 4 stages,  4 micro batches: bubble 43%
# 4 stages,  8 micro batches: bubble 27%
# 4 stages, 16 micro batches: bubble 16%
# 4 stages, 32 micro batches: bubble 9%
```

With one micro batch the pipeline is just naive model parallelism and 75 percent of the time is wasted. With 32 micro batches the bubble falls to 9 percent.

![Several mini-batches queued stage 2 processing batch 1 while stage 1 starts batch 2 stages continuously busy overall throughput increased](../images/pipeline-parallelism/1785865966298-903245629.png)

*This flow is how pipeline parallelism keeps GPUs working simultaneously on different micro batches rather than waiting idle.*

### 4.3 Data flow

Between stages only activations of size micro batch × sequence × hidden go forward and the same size of gradients goes back. There are no all-reduces inside the pipeline. This is why pipeline stages can sit on different nodes. The remaining bubble is reduced further by interleaved 1F1B from Megatron and by newer zero bubble schedules that split the backward pass into separate input and weight gradient parts.

![The pipeline bubble problem with early and late stages having some idle time more overlapping batches reducing this effect](../images/pipeline-parallelism/1785865967934-868489973.png)

*This is the remaining inefficiency pipeline parallelism manages rather than fully eliminates through careful scheduling.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A 48 layer model on 4 nodes puts 12 layers on each node as one stage. Each batch is cut into 16 micro batches. Activations flow from node to node and gradients flow back. Inside each node tensor parallelism often splits each stage across 8 GPUs.

![A very deep model split into stages multiple batches flowing through in an overlapping schedule reduced idle time faster overall throughput](../images/pipeline-parallelism/1785865969496-199764972.png)

*This end-to-end view is how pipeline parallelism improves on the basic model parallelism approach covered earlier in this module.*

### 5.2 Component interaction

- It improves on model parallelism from two lessons ago by filling the idle bubble.
- It pairs with tensor parallelism from the previous lesson. TP is used inside a node and PP across nodes.
- Micro batches work like gradient accumulation from the Training Fundamentals module. Gradients from several small batches are added before one optimizer step.
- The next lesson covers FSDP which shards parameters gradients and optimizer states across data parallel GPUs as another way to fit large models.

### 5.3 Scalability considerations

More stages mean less memory per GPU but a larger bubble for the same number of micro batches. To keep the bubble small the micro batch count must grow with the stage count. That makes the global batch larger. Very deep pipelines therefore need large batches or interleaved and zero bubble schedules.

### 5.4 Where it fits in production

Pipeline parallelism is used in the largest training runs together with tensor and data parallelism. It is rarely used for small fine-tunes where FSDP or LoRA on one node is simpler. Some inference engines also offer pipeline parallel options for spreading a model across nodes.

---

## 6. Examples

### 6.1 Beginner example

The timeline simulator in section 4.2 is the beginner example. Change stages and micro_batches and watch the dots which are idle slots shrink or grow.

### 6.2 Intermediate example

PyTorch has a native pipeline API in torch.distributed.pipelining. This script builds a 2 stage pipeline with 2 processes on a CPU using gloo and trains it with the GPipe schedule and 4 micro batches.

```python
import os
import torch
import torch.distributed as dist
import torch.multiprocessing as mp
import torch.nn as nn
from torch.distributed.pipelining import PipelineStage, ScheduleGPipe

def build_stage(rank):
    torch.manual_seed(rank)
    if rank == 0:
        return nn.Sequential(nn.Linear(8, 32), nn.ReLU(), nn.Linear(32, 32), nn.ReLU())
    return nn.Sequential(nn.Linear(32, 32), nn.ReLU(), nn.Linear(32, 1))

def run(rank, world_size):
    os.environ["MASTER_ADDR"] = "127.0.0.1"
    os.environ["MASTER_PORT"] = "29514"
    dist.init_process_group("gloo", rank=rank, world_size=world_size)
    device = torch.device("cpu")

    module = build_stage(rank)
    stage = PipelineStage(module, stage_index=rank, num_stages=world_size, device=device)
    schedule = ScheduleGPipe(stage, n_microbatches=4, loss_fn=nn.functional.mse_loss)
    optimizer = torch.optim.Adam(module.parameters(), lr=1e-2)

    g = torch.Generator().manual_seed(0)
    x = torch.randn(64, 8, generator=g)
    y = x.sum(dim=1, keepdim=True)

    for step in range(200):
        optimizer.zero_grad()
        if rank == 0:
            schedule.step(x)
        else:
            losses = []
            schedule.step(target=y, losses=losses)
        optimizer.step()
        if rank == world_size - 1 and step % 50 == 0:
            print(f"step {step} mean micro batch loss {torch.stack(losses).mean().item():.4f}")
    dist.destroy_process_group()

if __name__ == "__main__":
    mp.spawn(run, args=(2,), nprocs=2)

# Output:
# step 0 mean micro batch loss 8.6286
# step 50 mean micro batch loss 0.0356
# step 100 mean micro batch loss 0.0014
# step 150 mean micro batch loss 0.0002
```

Rank 0 feeds the inputs and rank 1 receives the targets and computes the loss. The schedule splits the 64 example batch into 4 micro batches and runs them through both stages. Swap ScheduleGPipe for Schedule1F1B to use the memory saving schedule.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Meta's Llama 3 paper describes pipeline parallelism across nodes as one of four parallelism dimensions for the 405B model. The team modified the schedule to handle different numbers of micro batches and balanced stages because the first and last stages also hold the embedding and output layers.

---

## 7. Code Implementation

### 7.1 Complete implementation

The old schedule printer only showed forward passes and never computed the bubble. This complete version simulates a 1F1B schedule with forward and backward work. It counts busy and idle slots per stage and peak micro batches held in memory and compares it with GPipe.

```python
def simulate(stages, micro_batches, policy):
    done_f = [[False] * micro_batches for _ in range(stages)]
    done_b = [[False] * micro_batches for _ in range(stages)]
    in_flight = [0] * stages
    peak = [0] * stages
    busy = [0] * stages
    t = 0
    while not all(all(row) for row in done_b):
        actions = []
        for s in range(stages):
            ready_b = [m for m in range(micro_batches) if not done_b[s][m] and done_f[s][m]
                       and (s == stages - 1 or done_b[s + 1][m])]
            ready_f = [m for m in range(micro_batches) if not done_f[s][m]
                       and (s == 0 or done_f[s - 1][m])]
            limit = stages - s if policy == "1f1b" else micro_batches
            if ready_b and (policy == "1f1b" or not ready_f):
                actions.append((s, "B", ready_b[0]))
            elif ready_f and in_flight[s] < limit:
                actions.append((s, "F", ready_f[0]))
        for s, kind, m in actions:
            busy[s] += 1
            if kind == "F":
                done_f[s][m] = True
                in_flight[s] += 1
                peak[s] = max(peak[s], in_flight[s])
            else:
                done_b[s][m] = True
                in_flight[s] -= 1
        t += 1
    return t, busy, peak

if __name__ == "__main__":
    for policy in ["gpipe", "1f1b"]:
        total, busy, peak = simulate(stages=4, micro_batches=8, policy=policy)
        idle = 1 - sum(busy) / (4 * total)
        print(f"{policy}: {total} slots, idle {idle:.0%}, peak micro batches held per stage {peak}")

# Output:
# gpipe: 22 slots, idle 27%, peak micro batches held per stage [8, 8, 8, 8]
# 1f1b: 22 slots, idle 27%, peak micro batches held per stage [4, 3, 2, 1]
```

### 7.2 Code explanation

- A forward on stage s needs the same micro batch's forward on stage s − 1. A backward needs the same micro batch's backward on stage s + 1.
- GPipe runs every forward first so each stage holds all 8 micro batches of activations at its peak.
- 1F1B limits stage s to stages − s micro batches in flight and prefers a backward when one is ready. Peak memory drops to 4 3 2 and 1 micro batches.
- Both take 22 slots with 27 percent idle which matches (p − 1) / (m + p − 1) = 3 / 11. 1F1B saves memory not bubble. Interleaving is what shrinks the bubble further.

### 7.3 Best coding practices

- Use torch.distributed.pipelining DeepSpeed PipelineModule or Megatron instead of a hand written scheduler.
- Use at least 4 times as many micro batches as stages to keep the bubble under about 20 percent.
- Prefer 1F1B or interleaved 1F1B over plain GPipe to limit activation memory.
- Balance stages by measured time. The first and last stages also hold embeddings and the output head so give them fewer transformer layers.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch torch.distributed.pipelining with ScheduleGPipe Schedule1F1B ScheduleInterleaved1F1B and zero bubble schedules.
- DeepSpeed with PipelineModule and its 1F1B style pipeline engine.
- Megatron-LM and Megatron Core with interleaved pipeline schedules.
- GPipe in Google's Lingvo framework where the synchronous micro batch approach was introduced.

### 8.2 Frameworks

PyTorch TorchTitan and NVIDIA NeMo combine pipeline tensor and data parallelism through configuration. DeepSpeed can combine its pipeline engine with ZeRO stage 1.

### 8.3 Tools

The PyTorch profiler and Nsight Systems show gaps on each GPU timeline. These are your bubbles. Per stage timing logs help rebalance layers. nvidia-smi alone is not enough because average utilisation hides the bubble pattern.

### 8.4 When to use each

| Situation | Choice |
|---|---|
| Model fits within one node with TP or FSDP | No pipeline parallelism |
| Model must span several nodes | Pipeline parallelism across nodes with TP inside each |
| Activation memory is tight | 1F1B rather than GPipe |
| Bubble still large with enough micro batches | Interleaved 1F1B or a zero bubble schedule |

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Fills most of the idle time of naive model parallelism.
- Needs only point to point communication between neighbouring stages so it works across nodes.
- Each GPU holds only its stage's weights and optimizer states.
- Gives the same result as training on the full batch at once because the optimizer steps once per batch.

### 9.2 Drawbacks

- A bubble of (p − 1) / (m + p − 1) always remains with simple schedules.
- Needs many micro batches which forces a large global batch.
- Unbalanced stages slow the whole pipeline down to the slowest stage.
- Harder to implement and debug than data parallelism or FSDP.

### 9.3 Trade-offs

More stages save memory but grow the bubble. More micro batches shrink the bubble but each one is smaller and less efficient on the GPU. 1F1B saves activation memory over GPipe without changing the bubble. Interleaving shrinks the bubble at the cost of more communication.

### 9.4 Common mistakes

- Using as many micro batches as stages or fewer so the bubble stays near half the step.
- Splitting layers evenly without accounting for the embedding and output head on the end stages.
- Forgetting that the loss is only on the last stage so logging from rank 0 shows nothing.
- Using pipeline parallelism inside one node when FSDP or TP would be simpler and faster.

---

## 10. Best Practices

### 10.1 Industry standards

Large training runs use TP inside nodes PP across nodes and data parallelism on top. Megatron's 2021 paper on efficient large scale training introduced the interleaved 1F1B schedule that most such setups use.

### 10.2 Optimization techniques

Use interleaved schedules with several virtual stages per GPU. Overlap send and receive with compute. Combine with activation checkpointing so each stage can hold more micro batches. Newer zero bubble schedules split backward into input gradient and weight gradient work to fill the remaining gaps.

### 10.3 Performance recommendations

Measure step time per stage and rebalance until the slowest stage is within about 10 percent of the fastest. Then increase micro batches until the bubble is small or memory runs out.

---

## 11. Real Company Usage

### 11.1 Google

Google's GPipe paper from 2019 introduced synchronous pipeline parallelism with micro batches and showed near linear scaling for very large image and translation models.

### 11.2 NVIDIA

NVIDIA's 2021 paper Efficient Large-Scale Language Model Training on GPU Clusters Using Megatron-LM introduced the interleaved 1F1B schedule and combined pipeline tensor and data parallelism.

### 11.3 Meta

Meta's Llama 3 paper describes pipeline parallelism as one of four parallelism dimensions used to train the 405B model and explains changes they made to the schedule.

### 11.4 PyTorch

PyTorch ships torch.distributed.pipelining with GPipe 1F1B interleaved and zero bubble schedules. TorchTitan uses it for large model pretraining.

### 11.5 Amazon

AWS SageMaker's model parallelism library supports pipeline parallelism with micro batches for large models.

### 11.6 Microsoft

Microsoft Research's 2019 PipeDream paper introduced the 1F1B idea. DeepSpeed provides a pipeline engine that is used together with ZeRO.

### 11.7 Production architecture

A typical layout uses tensor parallelism of 8 inside each node and pipeline parallelism of 4 to 16 across nodes. Data parallelism is added across copies of that group. The schedule is interleaved 1F1B with 4 or more micro batches per stage.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a pipeline planner. Given a number of stages and micro batches it prints the timeline bubble and peak memory for GPipe and 1F1B. Then run the real two stage pipeline from section 6.2 with each schedule.

### 12.2 Step-by-step implementation

1. Start from the simulator in section 7.1 and add a printed timeline like section 4.2.
2. Add an interleaved option where each GPU owns two virtual stages and compare the bubble.
3. Run the torch.distributed.pipelining script in section 6.2 with ScheduleGPipe and Schedule1F1B and compare losses.
4. Change n_microbatches to 2 4 and 8 and measure time per step.
5. Write down the setting that gives the best speed for your stage count.

### 12.3 Production-ready approach

In production use Megatron Core TorchTitan or DeepSpeed. Choose PP size from memory needs. Choose micro batches from the bubble formula. Profile once to rebalance stages and log the full parallel layout with each checkpoint.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Hangs happen when stages disagree on micro batch count or tensor shapes so a send waits for a receive that never comes. Shape errors happen when the last micro batch is smaller than the rest. Loss looks wrong when only the last stage computes it and other ranks report nothing.

### 13.2 Debugging techniques

Start with 2 stages on one machine and confirm the loss matches a single GPU run. Make the batch size divisible by the micro batch count. Profile one step to see which stage has the longest bars.

### 13.3 Monitoring

Track tokens per second and per stage step time. A widening gap between stages after a model change means rebalancing is needed.

### 13.4 Logging

Log PP size micro batch count schedule name and layers per stage. Checkpoints are saved per stage so this layout is needed to reload them.

### 13.5 Security

Pipeline stages on different nodes send activations over the network. Keep that traffic inside a private cluster network because activations can leak information about training data.

### 13.6 Cost optimization

The bubble is paid GPU time doing nothing. Going from 4 to 16 micro batches with 4 stages cuts it from 43 percent to 16 percent which directly lowers the cost of the run.

---

## 14. Summary

### 14.1 Key takeaways

- Pipeline parallelism splits layers into stages and feeds micro batches through them so stages work at the same time.
- The optimizer steps once per batch so results match normal training.
- The bubble is (p − 1) / (m + p − 1) for simple schedules. More micro batches shrink it.
- 1F1B saves activation memory and interleaved schedules shrink the bubble.

### 14.2 Important points to remember

- Use pipeline parallelism across nodes and tensor parallelism inside a node.
- Use at least 4 micro batches per stage.
- Balance stages by time including the embedding and output layers.
- The next lesson covers FSDP which shards parameters gradients and optimizer states across data parallel GPUs.

### 14.3 Quick revision

Pipeline parallelism puts layer groups on different GPUs and sends micro batches through them so all stages stay busy. The bubble is (p − 1) / (m + p − 1). 1F1B cuts activation memory and interleaving cuts the bubble. The next lesson covers FSDP which shards parameters gradients and optimizer states across data parallel GPUs.

