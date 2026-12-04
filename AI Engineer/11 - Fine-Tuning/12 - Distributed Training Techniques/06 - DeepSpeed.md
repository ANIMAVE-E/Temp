# DeepSpeed

*AI Engineer › Fine-Tuning › Distributed Training Techniques* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/deepspeed

The previous lesson covered FSDP which shards a model's parameters gradients and optimizer states across GPUs. This lesson covers DeepSpeed. It is Microsoft's open source training library for PyTorch and its ZeRO optimizer is the original idea that FSDP was later modelled on. DeepSpeed puts ZeRO sharding mixed precision CPU and NVMe offload activation checkpointing and pipeline parallelism behind one JSON config file.

![Distributed training complexity with DeepSpeed bundling sharding parallelism and optimization into a simplified path for training huge models](../images/deepspeed/1785866140992-933259820.png)

*This is exactly what DeepSpeed does: it bundles sharding parallelism and other optimizations together giving a simplified path to training huge models.*

---

## 1. Introduction

### 1.1 What is it?

DeepSpeed is an open source library from Microsoft that sits on top of PyTorch. You keep your normal model and dataset. You wrap them with one call deepspeed.initialize and pass a config. The returned engine then runs the forward pass loss scaling backward pass gradient sync optimizer step and checkpoint saving in the way the config describes. Changing from ZeRO stage 1 to stage 3 or turning on CPU offload is a config change and not a code rewrite.

### 1.2 Why does it exist?

Training with Adam in mixed precision needs about 16 bytes for every parameter before you count activations. That is 2 bytes for the bf16 or fp16 weights 2 bytes for the gradients and 12 bytes for the fp32 master weights momentum and variance (the optimizer states lesson covered these). A 7 billion parameter model therefore needs about 112 GB of state which does not fit on one 80 GB A100. Plain data parallelism makes it worse because every GPU keeps a full copy. DeepSpeed exists to remove that duplication with ZeRO and to push what is still too big into CPU RAM or NVMe without you writing the communication code yourself.

### 1.3 Why should you learn it?

Most popular fine-tuning tools accept a DeepSpeed config. The Hugging Face Trainer Accelerate Axolotl and LLaMA-Factory all do. When you fully fine-tune a 7B to 70B model on rented GPUs you will very likely meet a ds_config.json file. Knowing what each field does lets you fix out of memory errors and slow runs instead of copying configs from the internet and hoping.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> An all-in-one toolkit that bundles several specialized tools together saves a person from having to individually source and coordinate each one separately. DeepSpeed bundles distributed training techniques the same way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A Bengaluru startup has 8 A100 80 GB GPUs and wants to fully fine-tune a 13B model on Hindi customer support chats. Plain data parallelism needs about 13 x 16 = 208 GB of model state on every GPU so the job crashes at the first step. With a DeepSpeed config that turns on bf16 and ZeRO stage 3 the 8 GPUs share that state at about 26 GB each. The training script changes by only a few lines.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> FSDP from the previous lesson is PyTorch's built in version of the ZeRO stage 3 idea. DeepSpeed is where that idea started. It lets you choose how much to shard through ZeRO stages 1 2 and 3. It also adds CPU and NVMe offload and pipeline parallelism in the same framework so one config can describe the whole training setup.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| DeepSpeed | Microsoft's open source PyTorch library for memory efficient large model training |
| DeepSpeed engine | The wrapper returned by deepspeed.initialize that runs forward backward and step for you |
| ZeRO | Zero Redundancy Optimizer. Shards optimizer states (stage 1) plus gradients (stage 2) plus parameters (stage 3) across GPUs. The next three lessons cover each stage |
| ZeRO-Offload | Moves optimizer states and the optimizer step to CPU RAM to save GPU memory |
| ZeRO-Infinity | Extends offload to NVMe SSDs so models far bigger than total GPU memory can train |
| Config file | A JSON file (often ds_config.json) that lists batch sizes precision ZeRO stage offload and optimizer |
| Micro batch | The batch one GPU processes in one forward pass. Set by train_micro_batch_size_per_gpu |
| deepspeed launcher | The deepspeed command that starts one process per GPU on one or many machines |

### 3.2 Fundamental principles

Without DeepSpeed you would combine several separate pieces yourself: a distributed data parallel wrapper sharding logic automatic mixed precision with loss scaling gradient accumulation and checkpoint code that understands shards. DeepSpeed replaces all of that with one engine object and one config. The engine reads the config once at startup and then makes every training step follow it.

![Manual setup combining sharding parallelism and precision individually compared with DeepSpeed bundling them together in one framework](../images/deepspeed/1785866143075-966761051.png)

*This comparison is exactly why DeepSpeed has become such a popular choice for training large models efficiently.*

### 3.3 Important components

- deepspeed.initialize: takes your model parameters config and optional dataset and returns the engine optimizer data loader and scheduler.
- The JSON config: the single place where batch sizes precision ZeRO stage offload optimizer and scheduler are set.
- ZeRO: the memory sharding core with stages 1 2 and 3 covered in the next three lessons.
- Offload: optional CPU or NVMe offload of optimizer states and (in stage 3) parameters.
- Mixed precision: bf16 or fp16 with dynamic loss scaling handled inside engine.backward.
- The deepspeed launcher: starts one process per GPU and sets up the rank and world size for each.
- Checkpoint tools: engine.save_checkpoint writes sharded files and the zero_to_fp32.py script turns them back into one normal weights file.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Write a ds_config.json with batch sizes precision and the ZeRO stage.
> - Call deepspeed.initialize(model=model, model_parameters=model.parameters(), config=ds_config).
> - In the loop call engine(batch) for the forward pass then engine.backward(loss) then engine.step().
> - Start the script with the launcher for example deepspeed --num_gpus 8 train.py.
> - Save with engine.save_checkpoint and convert the shards with zero_to_fp32.py when you need a single weights file.

### 4.2 Internal processing

Inside engine.backward DeepSpeed scales the loss if fp16 is on and runs the backward pass. With ZeRO stage 2 or 3 it reduce-scatters gradients as they are produced so each GPU keeps only its own slice. engine.step counts micro batches and only runs the optimizer when gradient_accumulation_steps micro batches are done. At that point each GPU updates its own slice of the fp32 master weights and the new bf16 weights are shared back with an all-gather. The batch numbers must agree: train_batch_size = train_micro_batch_size_per_gpu x gradient_accumulation_steps x number of GPUs. DeepSpeed raises an error at startup if they do not.

![A training script with DeepSpeed configuration applying ZeRO sharding and mixed precision handling communication and memory automatically](../images/deepspeed/1785866144701-162269376.png)

*This flow is exactly how DeepSpeed removes much of the manual complexity involved in combining multiple distributed training techniques.*

### 4.3 Data flow

For one optimizer step the data moves like this. Each GPU reads its own micro batch from the distributed loader. The forward and backward passes run on that GPU. Gradients flow over NCCL to the GPU that owns each slice. Optimizer states never leave their owner GPU (or the CPU when offload is on). Only the updated weights travel back so every GPU can run the next forward pass.

![Key DeepSpeed features including ZeRO optimizer stages for memory sharding and mixed precision and pipeline parallelism support](../images/deepspeed/1785866146462-217936267.png)

*This is exactly the bundled feature set that makes DeepSpeed such a comprehensive tool for large-scale training.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A large model training job defines its setup through a DeepSpeed configuration file with DeepSpeed managing sharding parallelism and precision letting training run efficiently without manual low-level coordination.

![A large model training job with a DeepSpeed configuration file DeepSpeed managing sharding parallelism and precision training running efficiently](../images/deepspeed/1785866148079-962242115.png)

*This end-to-end view is exactly how DeepSpeed simplifies what would otherwise require manually coordinating several separate distributed training techniques.*

### 5.2 Component interaction

- The next lesson covers ZeRO stage 1 which shards only the optimizer states.
- FSDP from the previous lesson is PyTorch's native take on ZeRO stage 3 so the two lessons describe the same core idea from two libraries.
- Pipeline parallelism from this module is available in DeepSpeed through its PipelineModule class and fp16 and bf16 from the Training Infrastructure module are switched on through the config.
- Gradient checkpointing from the Training Infrastructure module is the usual partner of ZeRO because ZeRO saves model state memory and checkpointing saves activation memory.

### 5.3 Scalability considerations

ZeRO stages 1 and 2 add almost no extra communication over normal data parallelism so they scale well on one node and across nodes. Stage 3 gathers parameters for every layer in every forward and backward pass so it needs fast links such as NVLink inside a node and InfiniBand or fast Ethernet across nodes. Offload to CPU or NVMe saves GPU memory but adds PCIe traffic so it is a tool for fitting a model on few GPUs and not for speed.

### 5.4 Where it fits in production

In practice DeepSpeed shows up in two places. Teams fully fine-tune open models such as Llama Qwen or Mistral through the Hugging Face Trainer with a DeepSpeed config. Large pretraining runs combine DeepSpeed with Megatron tensor parallelism in the Megatron-DeepSpeed codebase. Cloud platforms such as Azure Machine Learning and Amazon SageMaker document how to run DeepSpeed jobs on their GPU clusters.

---

## 6. Examples

### 6.1 Beginner example

Fine-tune a 1B model on 2 GPUs through the Hugging Face Trainer. Point TrainingArguments to a ZeRO stage 2 config file. Fields set to auto are filled from TrainingArguments so the two never disagree.

```python
from transformers import TrainingArguments

args = TrainingArguments(
    output_dir="out",
    per_device_train_batch_size=4,
    gradient_accumulation_steps=8,
    bf16=True,
    deepspeed="ds_config_zero2.json",
)
```

```json
{
  "train_micro_batch_size_per_gpu": "auto",
  "gradient_accumulation_steps": "auto",
  "train_batch_size": "auto",
  "gradient_clipping": "auto",
  "bf16": {"enabled": "auto"},
  "zero_optimization": {
    "stage": 2,
    "overlap_comm": true,
    "contiguous_gradients": true
  }
}
```

Run it with deepspeed --num_gpus 2 train.py or with torchrun. Compare peak GPU memory with and without the deepspeed argument to see the saving from sharding the optimizer states and gradients.

### 6.2 Intermediate example

Fully fine-tune a 13B model on 8 GPUs. Switch the config to stage 3 so parameters are sharded as well. If memory is still short add "offload_optimizer": {"device": "cpu"} inside zero_optimization and turn on gradient checkpointing in the model. Expect each step to be slower than stage 2 because of the extra gathers.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> BigScience trained the 176 billion parameter BLOOM model in 2022 with Megatron-DeepSpeed on 384 A100 80 GB GPUs of the Jean Zay supercomputer in France. The run combined DeepSpeed ZeRO stage 1 with Megatron tensor parallelism and pipeline parallelism and used bf16. It is a well documented public example of DeepSpeed features working together at full scale.

---

## 7. Code Implementation

### 7.1 Complete implementation

The first block is runnable without GPUs. It estimates per GPU memory for model state at each ZeRO stage and builds a config whose batch sizes agree with each other.

```python
import json

BYTES_PER_PARAM = {"weights": 2, "grads": 2, "optimizer": 12}


def per_gpu_state_gb(num_params, num_gpus, zero_stage):
    weights = BYTES_PER_PARAM["weights"] * num_params
    grads = BYTES_PER_PARAM["grads"] * num_params
    optimizer = BYTES_PER_PARAM["optimizer"] * num_params
    if zero_stage >= 1:
        optimizer /= num_gpus
    if zero_stage >= 2:
        grads /= num_gpus
    if zero_stage >= 3:
        weights /= num_gpus
    return (weights + grads + optimizer) / 1e9


def build_ds_config(micro_batch, grad_accum, world_size, zero_stage):
    return {
        "train_batch_size": micro_batch * grad_accum * world_size,
        "train_micro_batch_size_per_gpu": micro_batch,
        "gradient_accumulation_steps": grad_accum,
        "bf16": {"enabled": True},
        "gradient_clipping": 1.0,
        "zero_optimization": {"stage": zero_stage},
    }


def batch_is_consistent(config, world_size):
    expected = (
        config["train_micro_batch_size_per_gpu"]
        * config["gradient_accumulation_steps"]
        * world_size
    )
    return expected == config["train_batch_size"]


if __name__ == "__main__":
    params = 7e9
    gpus = 8
    for stage in range(4):
        print(f"ZeRO stage {stage}: {per_gpu_state_gb(params, gpus, stage):.2f} GB per GPU")
    config = build_ds_config(micro_batch=4, grad_accum=8, world_size=gpus, zero_stage=2)
    print(json.dumps(config, indent=2))
    print("Batch sizes consistent:", batch_is_consistent(config, gpus))
```

Output:

```text
ZeRO stage 0: 112.00 GB per GPU
ZeRO stage 1: 38.50 GB per GPU
ZeRO stage 2: 26.25 GB per GPU
ZeRO stage 3: 14.00 GB per GPU
{
  "train_batch_size": 256,
  "train_micro_batch_size_per_gpu": 4,
  "gradient_accumulation_steps": 8,
  "bf16": {
    "enabled": true
  },
  "gradient_clipping": 1.0,
  "zero_optimization": {
    "stage": 2
  }
}
Batch sizes consistent: True
```

The second block is a real DeepSpeed training loop. It needs pip install deepspeed and CUDA GPUs and you start it with deepspeed --num_gpus 2 train.py.

```python
import deepspeed
import torch
from torch.utils.data import TensorDataset
from transformers import AutoModelForCausalLM

ds_config = {
    "train_micro_batch_size_per_gpu": 4,
    "gradient_accumulation_steps": 8,
    "bf16": {"enabled": True},
    "gradient_clipping": 1.0,
    "optimizer": {"type": "AdamW", "params": {"lr": 2e-5, "weight_decay": 0.01}},
    "zero_optimization": {"stage": 2, "overlap_comm": True},
}

model = AutoModelForCausalLM.from_pretrained("Qwen/Qwen2.5-0.5B")
input_ids = torch.randint(0, 1000, (512, 128))
dataset = TensorDataset(input_ids)

engine, optimizer, loader, _ = deepspeed.initialize(
    model=model,
    model_parameters=model.parameters(),
    training_data=dataset,
    config=ds_config,
)

for step, (batch,) in enumerate(loader):
    batch = batch.to(engine.device)
    loss = engine(input_ids=batch, labels=batch).loss
    engine.backward(loss)
    engine.step()
    if engine.global_rank == 0 and step % 50 == 0:
        print(f"step {step} loss {loss.item():.4f}")

engine.save_checkpoint("checkpoints", tag="final")
```

### 7.2 Code explanation

- per_gpu_state_gb uses the 2 + 2 + 12 bytes per parameter split and divides each part by the GPU count once its ZeRO stage shards it. Activations and temporary buffers come on top of these numbers.
- build_ds_config sets the three batch fields and checks they obey train_batch_size = micro batch x accumulation steps x GPUs which DeepSpeed enforces at startup.
- In the real loop deepspeed.initialize builds the optimizer from the config and returns a loader that gives each GPU its own share of the data.
- engine.backward replaces loss.backward and engine.step replaces optimizer.step plus zero_grad. Calling the plain PyTorch versions skips sharding and loss scaling.
- engine.save_checkpoint is called on every rank because each rank writes its own shard.

### 7.3 Best coding practices

- Start from a known config such as the ones shipped with Axolotl or LLaMA-Factory and change one field at a time.
- Use auto values when training through the Hugging Face Trainer so batch size learning rate and precision are set in only one place.
- Prefer bf16 on A100 H100 and newer GPUs. It needs no loss scaling and avoids fp16 overflow.
- Print the final config on rank 0 at startup so the log shows exactly what ran.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- DeepSpeed: Microsoft's library itself (pip install deepspeed).
- Hugging Face Transformers and Accelerate: pass a config path to TrainingArguments(deepspeed=...) or choose DeepSpeed in accelerate config.
- Megatron-DeepSpeed: combines DeepSpeed ZeRO with Megatron tensor and pipeline parallelism for pretraining.
- Axolotl and LLaMA-Factory: fine-tuning tools that ship ready ZeRO stage 1 2 and 3 config files.

### 8.2 Frameworks

You rarely call DeepSpeed directly in fine-tuning work. The Hugging Face Trainer and Accelerate create the engine for you from the config path. PyTorch Lightning offers a DeepSpeedStrategy. Writing the raw initialize loop is useful when you have a custom training loop or want full control.

### 8.3 Tools

ds_report prints which DeepSpeed CUDA ops are compatible with your setup. The built in flops profiler shows time and FLOPs per module. The helper functions estimate_zero2_model_states_mem_needs_all_live and estimate_zero3_model_states_mem_needs_all_live estimate memory before you launch. zero_to_fp32.py converts sharded checkpoints into a normal state dict.

### 8.4 When to use each

Use DeepSpeed when you need ZeRO stage 1 or 2 specifically when you need CPU or NVMe offload or when your recipe already uses it. Use PyTorch FSDP when you want to stay inside native PyTorch with no extra dependency. For a model that already fits on one GPU with LoRA you need neither.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- One config file controls sharding precision offload accumulation and clipping.
- ZeRO stages let you trade memory for communication step by step instead of all or nothing.
- Offload lets a small team fine-tune models that would otherwise need many more GPUs.
- First class support in the Hugging Face Trainer and Accelerate makes adoption easy.

### 9.2 Drawbacks

- The config has many fields and the wrong mix gives errors that are hard to read.
- Some features compile CUDA extensions at first use which can fail when CUDA and PyTorch versions do not match.
- Checkpoints are saved as shards and need conversion before loading with plain from_pretrained.
- Stage 3 and offload slow each step and need fast GPU links to stay efficient.

### 9.3 Trade-offs

Every step up in ZeRO stage or offload saves GPU memory and costs extra communication time. The usual approach is to pick the lowest stage that fits the model with a sensible micro batch since that gives the fastest steps.

### 9.4 Common mistakes

- Choosing stage 3 with offload by default when stage 2 already fits so training runs much slower than needed.
- Setting train_batch_size by hand so it no longer matches micro batch x accumulation x GPUs which stops the job at startup.
- Calling loss.backward() and optimizer.step() instead of engine.backward and engine.step.
- Using fp16 for a model trained in bf16 and getting overflow and skipped steps.
- Saving a stage 3 model with model.save_pretrained on one rank and getting empty or partial weights.

---

## 10. Best Practices

### 10.1 Industry standards

Teams start from a tested config for a similar model size and GPU type then change one setting at a time. They keep the config in version control next to the training script so every run can be reproduced.

### 10.2 Optimization techniques

Move up the stages only when needed: stage 1 then stage 2 then stage 3 then CPU offload then NVMe offload. Combine with gradient checkpointing before adding offload because checkpointing is usually cheaper. Turn on overlap_comm so gradient communication runs while the backward pass is still computing.

### 10.3 Performance recommendations

Run 20 to 50 steps with each candidate config and record peak memory and tokens per second. Pick the config with the best throughput that leaves some memory headroom then start the full run.

---

## 11. Real Company Usage

### 11.1 Microsoft

Microsoft built DeepSpeed and published the ZeRO paper in 2019. It used ZeRO to train the 17 billion parameter Turing-NLG model in 2020 and later trained the 530 billion parameter Megatron-Turing NLG with NVIDIA using Megatron-DeepSpeed.

### 11.2 BigScience

The BigScience research group trained the open BLOOM 176B model with Megatron-DeepSpeed on 384 A100 GPUs. Its training code and configs are public so you can read a real large scale DeepSpeed setup.

### 11.3 Meta

Meta's PyTorch team built FSDP as a native implementation of the ZeRO stage 3 idea and Meta's own Llama training uses its in house PyTorch stack. Many community recipes that fine-tune Llama models do use DeepSpeed through the Hugging Face Trainer.

### 11.4 Hugging Face

Hugging Face maintains a DeepSpeed integration in Transformers and Accelerate including the auto config values used in this lesson. Its documentation is the most common starting point for DeepSpeed fine-tuning.

### 11.5 Amazon

AWS documents running DeepSpeed training on Amazon SageMaker and on EC2 GPU clusters so teams can use the same configs in managed training jobs.

### 11.6 Fine-tuning tools

Open source fine-tuning tools such as Axolotl and LLaMA-Factory ship ready ZeRO stage 1 2 and 3 config files. Many people in the community fine-tune open models with these files without writing any DeepSpeed code.

### 11.7 Production architecture

A typical fine-tuning pipeline stores the dataset and base model in object storage. It launches a multi GPU job with the deepspeed launcher or torchrun and a versioned ds_config.json. It saves sharded checkpoints every few hundred steps and converts the final checkpoint with zero_to_fp32.py before evaluation and deployment.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a planner script that takes a model size and a GPU count and memory then picks the lowest ZeRO stage that fits and writes a valid ds_config.json.

### 12.2 Step-by-step implementation

1. Reuse per_gpu_state_gb from section 7 and add an activation allowance such as 20 percent of GPU memory.
2. Loop over stages 0 to 3 and pick the first one whose total fits. If none fits add CPU offload of the optimizer and recompute.
3. Build the config with build_ds_config and check the batch rule.
4. Write the config to disk with json.dump and print the chosen stage with the estimated memory.
5. If you have access to 2 GPUs run the Trainer example from section 6 with the generated file and compare real peak memory from torch.cuda.max_memory_allocated with your estimate.

### 12.3 Production-ready approach

For production add the planner output to the job record and fail early if the estimate is above the GPU limit. Keep a small set of reviewed config templates per model size so people do not invent new configs for every run.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are a train_batch_size that does not match the other batch fields and a model saved from only one rank under stage 3. Another is fp16 loss scale messages such as OVERFLOW followed by skipped steps. CUDA op build errors appear when the installed CUDA toolkit does not match the one PyTorch was built with.

### 13.2 Debugging techniques

Run ds_report first to check the environment. Start with 2 GPUs and a tiny model to prove the config works. If memory runs out lower the micro batch then turn on gradient checkpointing then raise the ZeRO stage. If training hangs check that every rank reaches the same collective calls such as save_checkpoint.

### 13.3 Monitoring

Track loss learning rate gradient norm and the loss scale (with fp16) every step. Track peak GPU memory and tokens per second so you notice when offload or stage 3 makes the job too slow. The wall_clock_breakdown option prints time spent in forward backward and step.

### 13.4 Logging

Log the full DeepSpeed config the DeepSpeed and PyTorch versions the number of GPUs and the git commit of the training code for every run.

### 13.5 Security

Keep the ports used by the launcher and NCCL inside a private network or VPC. The hostfile used for multi node runs should list only trusted machines because each node runs the full training script.

### 13.6 Cost optimization

The right ZeRO stage can let you use 8 GPUs instead of 16 or move from 80 GB GPUs to cheaper 40 GB or 48 GB cards. Offload trades GPU cost for longer run time so compare the total bill and not just the GPU count.

---

## 14. Summary

### 14.1 Key takeaways

- DeepSpeed is Microsoft's PyTorch library that runs training through one engine and one JSON config.
- Its ZeRO stages shard optimizer states gradients and parameters and FSDP is PyTorch's native version of ZeRO stage 3.
- Mixed precision Adam needs about 16 bytes per parameter which is why sharding is needed for 7B and larger models.
- Offload to CPU or NVMe fits bigger models at the cost of speed.

### 14.2 Important points to remember

- Use engine.backward and engine.step instead of the plain PyTorch calls.
- Keep train_batch_size equal to micro batch x accumulation steps x GPUs or use auto with the Trainer.
- Pick the lowest ZeRO stage that fits and convert sharded checkpoints with zero_to_fp32.py.
- The next lesson covers ZeRO stage 1 the first level of DeepSpeed's memory sharding.

### 14.3 Quick revision

DeepSpeed wraps your PyTorch model in an engine controlled by a JSON config. Its ZeRO stages remove the copies of training state that plain data parallelism keeps on every GPU and offload can move the rest to CPU or NVMe. The next lesson covers ZeRO stage 1 which shards only the optimizer states.

