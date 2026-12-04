# Accelerate

*AI Engineer › Hugging Face Ecosystem › Hugging Face Ecosystem* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/huggingface/accelerate

The previous lesson covered TRL the library for SFT and alignment training. This lesson covers Accelerate the Hugging Face library that lets one plain PyTorch training loop run on a CPU a single GPU many GPUs or several machines. You add a few lines to your loop and choose the hardware setup at launch time instead of rewriting code.

![The same training script running unchanged on CPU one GPU or many GPUs with Accelerate handling hardware differences automatically](../images/accelerate/1785871184417-123509675.png)

*This is exactly what Accelerate does: it lets the same training script run unchanged across very different hardware setups handling the differences automatically.*

---

## 1. Introduction

### 1.1 What is it?

Accelerate is a thin layer over PyTorch distributed training. You create an Accelerator object pass your model optimizer and data loader to accelerator.prepare and replace loss.backward() with accelerator.backward(loss). Then the accelerate launch command starts the right number of processes and applies the settings you chose such as multi GPU data parallelism bf16 mixed precision FSDP or DeepSpeed ZeRO.

### 1.2 Why does it exist?

Raw PyTorch distributed code needs process group setup device placement DistributedSampler wrapping models in DDP or FSDP gradient scaling for fp16 and care to print or save only on the main process. Every team rewrote this glue and got it slightly wrong. Accelerate puts it behind one object so the training logic stays readable and the hardware choice moves to a config file.

### 1.3 Why should you learn it?

The Hugging Face Trainer and TRL trainers you use in this module run on top of Accelerate and accelerate launch is how you start them on many GPUs. Knowing Accelerate helps you understand what those trainers do with devices and processes and lets you write a custom loop when Trainer does not fit.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A travel adapter lets the same phone charger work in India the UK or the US. The charger does not change. Only the plug does. Accelerate is the adapter between your training loop and the hardware. You keep the loop and change the launch config.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team builds a training loop on a laptop with a small sample of data. Later they rent a machine with 8 GPUs to train on the full dataset. With Accelerate they run accelerate config once on the new machine and start the same script with accelerate launch. No DDP code is written by hand.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Data parallelism mixed precision FSDP and ZeRO from the Training Infrastructure and Distributed Training modules are the ideas. Accelerate is how you switch them on in practice through config flags instead of writing them yourself.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Accelerator | The core object. It knows the device the process rank and the precision and wraps your training objects |
| prepare() | Moves the model to the right device wraps it for DDP FSDP or DeepSpeed and shards the data loader across processes |
| accelerator.backward() | Replaces loss.backward() so mixed precision scaling and DeepSpeed hooks work |
| accelerate config | An interactive command that writes a default config file describing GPUs precision and backend |
| accelerate launch | Starts one process per device using that config or command line flags |
| Main process | Process rank 0. Logging and saving usually happen only here |

### 3.2 Fundamental principles

Accelerate does not guess how to train. Device detection is automatic so a single process picks CUDA MPS or CPU on its own. Everything else such as the number of processes mixed precision and whether to use FSDP or DeepSpeed comes from the config file or launch flags. That split keeps the script portable and the hardware choice explicit.

![Manual setup requiring rewritten code for each hardware configuration compared with Accelerate letting the same code run across different setups](../images/accelerate/1785871186402-582994262.png)

*This comparison is exactly why Accelerate has become the standard way to write portable scalable training code.*

### 3.3 Important components

- The Accelerator object which wraps model optimizer data loader and scheduler.
- The launch config written by accelerate config and read by accelerate launch.
- Integrations for DDP FSDP DeepSpeed and mixed precision (fp16 bf16 and fp8 on supported GPUs).
- Helpers such as gather for collecting metrics from all processes print that prints once and save that saves once.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Create an Accelerator in your script.
> - Pass model optimizer and data loader through accelerator.prepare.
> - Use accelerator.backward(loss) in the loop.
> - Run accelerate config once per machine.
> - Start training with accelerate launch train.py.

### 4.2 Internal processing

accelerate launch reads the config sets environment variables such as the world size and rank and starts one Python process per device. In each process Accelerator reads those variables joins the process group and picks its device. prepare then wraps the model in DistributedDataParallel FSDP or a DeepSpeed engine and gives each process a different slice of every batch. After backward the gradients are averaged across processes so every copy of the model takes the same optimizer step.

![A training script wrapped with Accelerate detecting hardware automatically applying data parallelism or mixed precision as needed running efficiently](../images/accelerate/1785871188031-790571243.png)

*This flow is exactly how Accelerate turns the distributed training techniques covered in an earlier module into an automatic portable workflow.*

### 4.3 Data flow

Each process loads the same script and model. The data loader is split so process 0 sees one part of the data and process 1 another. Forward and backward run locally then gradients are all reduced across GPUs. Metrics computed per process are combined with accelerator.gather and only the main process prints or saves the final model.

![Key Accelerate features including multi-GPU and multi-node support and mixed precision and DeepSpeed integration](../images/accelerate/1785871189775-776632738.png)

*This is exactly the breadth of hardware scenarios Accelerate is designed to handle automatically.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

One training script plus one config file per environment: a laptop config with a single device a workstation config with 4 GPUs and bf16 and a cluster config with FSDP across nodes. The same script runs in all three and the Transformers PEFT and TRL objects inside it are wrapped by Accelerate.

![A training script across environments with Accelerate wrapping model optimizer and data loader hardware details handled automatically consistent behavior](../images/accelerate/1785871191213-111194738.png)

*This end-to-end view is exactly how Accelerate fits into a portable scalable training pipeline built on top of Transformers.*

### 5.2 Component interaction

- The next lesson covers Unsloth a library that makes single GPU LoRA and QLoRA training much faster.
- This connects directly to data parallelism and mixed precision (fp16 and bf16) covered in the Training Infrastructure and Distributed Training modules.
- It also connects to FSDP and DeepSpeed covered in the Distributed Training module since Accelerate can turn them on from its config.

### 5.3 Scalability considerations

Scaling from one GPU to eight changes only the launch config. For multi node training you also set the number of machines the machine rank and the main process address. For models too large for one GPU you switch the backend to FSDP or DeepSpeed ZeRO 3 so weights are sharded across GPUs.

### 5.4 Where it fits in production

In production most teams use Accelerate indirectly through Trainer or TRL. They still use accelerate launch with a checked in config file so a training job on a cluster is reproducible.

---

## 6. Examples

### 6.1 Beginner example

Check what Accelerate sees on your machine. This prints the device the number of processes and the precision.

```python
from accelerate import Accelerator

accelerator = Accelerator()
print(accelerator.device, accelerator.num_processes, accelerator.mixed_precision)
```

On a Mac it prints mps 1 no. On an NVIDIA machine it prints cuda 1 no and on a CPU only machine cpu 1 no. Running accelerate env in a terminal prints the same details along with library versions.

### 6.2 Intermediate example

Scale the training script from section 7 to more GPUs and bf16 without touching its code. Only the launch command changes.

```bash
accelerate config
accelerate launch train.py
accelerate launch --multi_gpu --num_processes 4 --mixed_precision bf16 train.py
```

The first command asks a few questions and saves a default config. The second uses that config. The third overrides it from the command line to run four processes on four GPUs in bf16.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team fine-tunes a 7B model with TRL's SFTTrainer. On a single GPU workstation they run python train.py. On an 8 GPU node they run accelerate launch with a config that enables FSDP and bf16. The script and the Trainer arguments stay the same and the job finishes about eight times sooner.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete Accelerate training loop for a small classifier. It runs on CPU MPS or a GPU as is and on several GPUs through accelerate launch.

```python
import torch
from accelerate import Accelerator
from accelerate.utils import set_seed
from torch import nn
from torch.utils.data import DataLoader, TensorDataset


def main():
    accelerator = Accelerator()
    set_seed(42)

    x = torch.randn(512, 10)
    y = (x[:, 0] + x[:, 1] > 0).long()
    loader = DataLoader(TensorDataset(x, y), batch_size=32, shuffle=True)

    model = nn.Sequential(nn.Linear(10, 32), nn.ReLU(), nn.Linear(32, 2))
    optimizer = torch.optim.AdamW(model.parameters(), lr=1e-2)
    loss_fn = nn.CrossEntropyLoss()

    model, optimizer, loader = accelerator.prepare(model, optimizer, loader)
    accelerator.print(f"Device: {accelerator.device} | processes: {accelerator.num_processes} | precision: {accelerator.mixed_precision}")

    for epoch in range(3):
        model.train()
        total_loss = torch.zeros((), device=accelerator.device)
        for inputs, labels in loader:
            optimizer.zero_grad()
            loss = loss_fn(model(inputs), labels)
            accelerator.backward(loss)
            optimizer.step()
            total_loss += loss.detach()
        mean_loss = accelerator.gather(total_loss).mean().item() / len(loader)
        accelerator.print(f"epoch {epoch} loss {mean_loss:.4f}")

    accelerator.wait_for_everyone()
    unwrapped = accelerator.unwrap_model(model)
    accelerator.save(unwrapped.state_dict(), "classifier.pt")
    accelerator.print("saved classifier.pt")


if __name__ == "__main__":
    main()
```

Output on a single device:

```text
Device: cpu | processes: 1 | precision: no
epoch 0 loss 0.5635
epoch 1 loss 0.2536
epoch 2 loss 0.1205
saved classifier.pt
```

The device line shows cuda or mps when one is available and the loss values can differ slightly on other hardware. Setting ACCELERATE_USE_CPU=1 forces the CPU.

### 7.2 Code explanation

- Accelerator() reads the launch environment and picks the device. set_seed makes the run repeatable on every process.
- prepare moves the model to the device and on multi GPU runs wraps it in DDP and shards the data loader so each process sees different batches.
- accelerator.backward(loss) replaces loss.backward() so mixed precision and DeepSpeed work without code changes.
- accelerator.gather collects the loss from every process and accelerator.print prints only once.
- wait_for_everyone and unwrap_model make sure the saved weights come from the plain model and not the DDP wrapper.

### 7.3 Best coding practices

- Do not call .to(device) or .cuda() yourself. Let prepare place everything.
- Use accelerator.print accelerator.save and is_main_process so logs and files are written once.
- Gather metrics before computing averages or each GPU reports only its own slice.
- Test with one process first then scale up with accelerate launch.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Accelerate itself installed with pip install accelerate.
- PyTorch DDP and FSDP plus DeepSpeed which Accelerate can enable from its config.
- Transformers Trainer TRL and PEFT which use Accelerate internally.

### 8.2 Frameworks

Trainer and TRL trainers create an Accelerator for you so you rarely touch it directly. Diffusers training scripts and many research repositories use a raw Accelerate loop like the one in section 7.

### 8.3 Tools

accelerate config writes the launch config. accelerate env prints versions and hardware for bug reports. accelerate estimate-memory estimates how much memory a Hub model needs before you download it.

### 8.4 When to use each

Use Trainer or TRL when your task fits them since they already use Accelerate. Write your own Accelerate loop when you need custom training logic. Use raw torch.distributed only when you need control that Accelerate does not expose.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Accelerate lets the same training script scale from a single device to large multi-node clusters.
- It integrates seamlessly with the broader Hugging Face ecosystem.

### 9.2 Drawbacks

- Advanced setups such as custom tensor or pipeline parallel layouts need tools like Megatron or DeepSpeed directly.
- When something goes wrong you still need to understand DDP FSDP or ZeRO to debug it.
- Config files and launch flags interact so a stale default config can silently override what you expect.

### 9.3 Trade-offs

Accelerate trades some low-level control for a much more portable less error-prone training setup across hardware configurations.

### 9.4 Common mistakes

- Calling model.to("cuda") manually and getting device mismatch errors after prepare.
- Running python train.py on an 8 GPU machine and wondering why only one GPU is busy. Use accelerate launch.
- Logging or saving from every process so files are written eight times or corrupted.
- Reporting per process metrics without gather.

---

## 10. Best Practices

### 10.1 Industry standards

Teams keep a launch config per environment in the repository and start every job with accelerate launch so runs are reproducible.

### 10.2 Optimization techniques

Turn on bf16 mixed precision on GPUs that support it. Use gradient accumulation through Accelerator(gradient_accumulation_steps=n) with the accelerator.accumulate(model) context. Switch to FSDP or DeepSpeed when the model does not fit on one GPU.

### 10.3 Performance recommendations

Test on one device first then on two processes before scaling to many so problems show up while runs are still cheap.

---

## 11. Real Company Usage

### 11.1 Hugging Face Trainer

The Transformers Trainer is built on Accelerate so every Trainer based fine-tuning run uses it for devices mixed precision and distributed training.

### 11.2 TRL and PEFT

TRL trainers such as SFTTrainer and DPOTrainer extend Trainer and their documentation uses accelerate launch for multi GPU runs.

### 11.3 Diffusers

The official Diffusers training examples for image models are written as Accelerate training loops.

### 11.4 Axolotl

Axolotl covered later in this module launches its training through Accelerate so the same YAML config runs on one or many GPUs.

### 11.5 Big model inference

device_map="auto" in Transformers relies on Accelerate to split a large model across GPUs CPU memory and disk when it does not fit on one GPU.

### 11.6 FSDP and DeepSpeed

Accelerate exposes PyTorch FSDP and Microsoft DeepSpeed ZeRO through its config so teams can switch sharding strategies without changing training code.

### 11.7 Production architecture

A typical production training pipeline uses Accelerate to keep the same training script portable from development through large-scale deployment.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Train the small classifier from section 7 with Accelerate and then scale it.

### 12.2 Step-by-step implementation

1. Run the script with python on your laptop and note the device and loss.
2. Add gradient accumulation with Accelerator(gradient_accumulation_steps=4) and the accumulate context.
3. Run accelerate config and start the script with accelerate launch.
4. If you have access to a multi GPU machine run it with --multi_gpu and compare time per epoch.

### 12.3 Production-ready approach

A production-ready approach keeps the training loop hardware agnostic stores one launch config per environment logs only from the main process gathers metrics across processes and saves unwrapped weights.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are device mismatch errors from manual .to() calls a job that hangs because one process skipped a collective call such as gather and duplicated checkpoints from saving on every process.

### 13.2 Debugging techniques

Run accelerate env and check the config file being used. Reproduce on one process first. For hangs make sure every process reaches the same gather and wait_for_everyone calls and set NCCL_DEBUG=INFO to see communication errors.

### 13.3 Monitoring

Watch GPU utilisation on every device with nvidia-smi. One busy GPU and seven idle ones usually means the script was started with python instead of accelerate launch.

### 13.4 Logging

Log the Accelerate launch configuration used for every training run for reproducibility.

### 13.5 Security

Multi node training opens ports between machines. Run it inside a private network or VPC and never expose the main process port to the internet.

### 13.6 Cost optimization

Developing on one cheap device and moving to expensive multi GPU hardware only for the full run keeps costs down. bf16 and FSDP also let you use fewer or smaller GPUs for the same model.

---

## 14. Summary

### 14.1 Key takeaways

- Accelerate lets one PyTorch training loop run on CPU one GPU many GPUs or many machines.
- You add Accelerator prepare and accelerator.backward and choose hardware with accelerate config and accelerate launch.
- Trainer and TRL use it internally and it can enable mixed precision FSDP and DeepSpeed.

### 14.2 Important points to remember

- Let prepare handle devices and log or save only on the main process.
- Precision and multi GPU settings come from the launch config not from automatic detection.
- The next lesson covers Unsloth a library that makes single GPU LoRA and QLoRA training much faster.

### 14.3 Quick revision

Accelerate wraps a PyTorch training loop so the same script runs on any hardware with precision and distribution chosen by the launch config. The next lesson covers Unsloth a library that makes single GPU LoRA and QLoRA training much faster.

