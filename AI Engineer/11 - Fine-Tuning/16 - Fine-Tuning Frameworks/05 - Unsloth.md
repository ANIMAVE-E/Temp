# Unsloth

*AI Engineer › Fine-Tuning › Fine-Tuning Frameworks* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/unsloth

The previous lesson covered Accelerate which runs the same training code on one GPU or many. This lesson covers Unsloth an open source library that makes LoRA and QLoRA fine-tuning on a single GPU much faster and lighter on memory by replacing slow parts of the model with hand written GPU kernels.

![A standard LoRA fine-tuning setup with optimized kernels speeding up and shrinking training achieving faster training with lower memory use and same results](../images/unsloth/1785871290371-698801689.png)

*This is exactly what Unsloth does: it applies optimized kernels to standard LoRA fine-tuning achieving significantly faster training and lower memory use while producing the same results.*

---

## 1. Introduction

### 1.1 What is it?

Unsloth is a fine-tuning library built on Transformers PEFT and TRL. You load a model with FastLanguageModel.from_pretrained add LoRA adapters with FastLanguageModel.get_peft_model and then train with the usual TRL SFTTrainer. Behind the scenes Unsloth swaps attention MLP RoPE cross entropy and LoRA layers for kernels written in OpenAI Triton with hand derived backward passes.

### 1.2 Why does it exist?

Generic PyTorch code runs each small operation as its own GPU kernel and stores many intermediate tensors for the backward pass. For LoRA training that wastes both time and memory. Unsloth fuses these operations and recomputes cheap values instead of storing them. The project reports roughly 2x faster training and large VRAM savings on supported models with no approximation since the math is exact and only the implementation changes. Real gains depend on the model GPU and sequence length.

### 1.3 Why should you learn it?

Most learners and small teams in India fine-tune on one rented GPU or a free Colab or Kaggle T4. Unsloth often decides whether a 7B or 8B model fits on that GPU at all. Its API is also a short path from the LoRA and QLoRA theory you learnt earlier to a working fine-tuned model that you can export to GGUF for Ollama or llama.cpp.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A stock car and a tuned rally car have the same engine design. The rally team changes the intake the exhaust and the gearing so the same engine gives more power from the same fuel. Unsloth does that for LoRA training. The model and the maths stay the same and the code that runs them on the GPU is rewritten to waste less.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A two person startup wants to fine-tune an 8B model on Hinglish support chats. A cloud A100 costs far more per hour than the 24 GB GPU they already own. With 16 bit weights the model alone needs about 16 GB before any activations. With Unsloth QLoRA the weights drop to about 4 GB and the run fits on their GPU with room for longer sequences.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> PEFT and Accelerate covered earlier make fine-tuning cheaper in general. Unsloth goes one level lower and optimises the GPU kernels themselves so the same LoRA run needs less time and memory.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Kernel | A function that runs on the GPU. Unsloth writes custom fused kernels in Triton |
| Kernel fusion | Doing several operations in one kernel so intermediate results never go back to slow GPU memory |
| FastLanguageModel | Unsloth's class for loading a patched model and adding LoRA adapters |
| Unsloth gradient checkpointing | use_gradient_checkpointing="unsloth" which offloads saved activations to CPU memory to allow longer sequences |
| Pre-quantized uploads | 4 bit and dynamic 4 bit versions of popular models that Unsloth publishes under the unsloth organisation on the Hugging Face Hub |

### 3.2 Fundamental principles

Plain PEFT is general and works with any architecture in Transformers. Unsloth keeps the same training recipe but patches the model at load time with optimised code paths for popular families such as Llama Mistral Qwen Gemma and Phi. Models without special kernels can still run through Unsloth but see smaller gains. That is why benchmarking on your own model and GPU matters.

![Standard PEFT setup being general purpose and broadly compatible compared with Unsloth being specialized and highly optimized for speed and memory](../images/unsloth/1785871292728-830780682.png)

*This comparison is exactly why Unsloth achieves such large speedups focusing its optimization effort on a narrower well-supported set of models.*

### 3.3 Important components

- Optimised kernels for attention MLP RoPE embeddings RMSNorm cross entropy and LoRA matrices.
- A memory saving gradient checkpointing mode that offloads activations to system RAM.
- Integration with TRL trainers so SFT DPO and GRPO style training use the usual APIs.
- Export helpers: save_pretrained for adapters save_pretrained_merged for merged 16 bit weights and save_pretrained_gguf for llama.cpp and Ollama.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Import unsloth before transformers and trl so its patches apply.
> - Load the model with FastLanguageModel.from_pretrained (load_in_4bit=True for QLoRA).
> - Add adapters with FastLanguageModel.get_peft_model.
> - Train with TRL's SFTTrainer as usual.
> - Save the adapter or export merged or GGUF weights.

### 4.2 Internal processing

When you call from_pretrained Unsloth loads the Transformers model and replaces the forward and backward functions of its layers with its own kernels. get_peft_model attaches LoRA weights through PEFT and marks the base weights frozen. During training each LoRA layer computes the frozen projection and the low rank update in fused steps and the backward pass is computed by hand written derivatives instead of autograd storing every intermediate tensor.

![A supported model loaded with Unsloth optimized kernels replacing standard operations automatically training completing faster with less memory](../images/unsloth/1785871294682-425476675.png)

*This flow is exactly how Unsloth speeds up an otherwise standard LoRA fine-tuning workflow largely behind the scenes.*

### 4.3 Data flow

The speedup comes from three places: fewer kernel launches through fusion less memory traffic since intermediates stay in fast on chip memory and smaller activation memory through recomputation and offloading. Saved memory can be spent on a bigger batch or a longer max_seq_length which also improves throughput.

![Unsloth achieving large speedups through custom hand-optimized GPU kernels and reduced memory overhead during training](../images/unsloth/1785871297131-451258993.png)

*This is exactly the specialized engineering work that lets Unsloth outperform general-purpose fine-tuning setups on supported models.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A fine-tuning job on one GPU loads a 4 bit model through Unsloth trains LoRA adapters with TRL and saves a small adapter folder. The same script can then export a merged model for vLLM or a GGUF file for local inference.

![A fine-tuning job on limited hardware with Unsloth applying optimized kernels training running faster with reduced memory larger models feasible](../images/unsloth/1785871299138-240752952.png)

*This end-to-end view is exactly why Unsloth has become popular for individual developers and teams with limited GPU budgets.*

### 5.2 Component interaction

- The next lesson covers Axolotl a configuration driven framework for fine-tuning workflows which can use some Unsloth style kernels.
- This connects directly to LoRA QLoRA and 4 bit quantization covered in earlier modules since Unsloth accelerates exactly that kind of training.
- It also connects to flash attention and gradient checkpointing covered in an earlier module since Unsloth uses the same ideas of saving memory traffic and recomputing activations.

### 5.3 Scalability considerations

Unsloth shines on a single GPU. Its open source version has historically focused on one GPU and multi GPU support has been more limited and newer than Accelerate DeepSpeed or FSDP. For large multi node jobs teams usually reach for those tools or for Axolotl.

### 5.4 Where it fits in production

Unsloth is common for experiments and for small production fine-tunes where one GPU is enough. A typical pipeline trains with Unsloth merges the adapter and serves the result with vLLM or exports GGUF for on device or CPU inference.

---

## 6. Examples

### 6.1 Beginner example

Load a 4 bit model and attach LoRA adapters. This runs on a free Colab T4 GPU and prints how few parameters are actually trained.

```python
from unsloth import FastLanguageModel

model, tokenizer = FastLanguageModel.from_pretrained(
    model_name="unsloth/Qwen2.5-1.5B-Instruct",
    max_seq_length=2048,
    load_in_4bit=True,
)

model = FastLanguageModel.get_peft_model(
    model,
    r=16,
    lora_alpha=16,
    lora_dropout=0,
    target_modules=["q_proj", "k_proj", "v_proj", "o_proj", "gate_proj", "up_proj", "down_proj"],
    use_gradient_checkpointing="unsloth",
    random_state=3407,
)
model.print_trainable_parameters()
```

print_trainable_parameters reports the trainable LoRA weights which are a small fraction (well under 5 percent) of the full model. Unsloth needs an NVIDIA GPU with CUDA for this code and it will not run on a Mac CPU.

### 6.2 Intermediate example

Train the adapter on a chat dataset with TRL's SFTTrainer and save both the adapter and a merged model. The data file is a JSONL with a messages list per line.

```python
from unsloth import FastLanguageModel
from datasets import load_dataset
from trl import SFTConfig, SFTTrainer

model, tokenizer = FastLanguageModel.from_pretrained(
    model_name="unsloth/Qwen2.5-1.5B-Instruct",
    max_seq_length=2048,
    load_in_4bit=True,
)
model = FastLanguageModel.get_peft_model(
    model,
    r=16,
    lora_alpha=16,
    lora_dropout=0,
    target_modules=["q_proj", "k_proj", "v_proj", "o_proj", "gate_proj", "up_proj", "down_proj"],
    use_gradient_checkpointing="unsloth",
)

dataset = load_dataset("json", data_files="data/tickets.jsonl", split="train")


def to_text(example):
    text = tokenizer.apply_chat_template(example["messages"], tokenize=False)
    return {"text": text}


dataset = dataset.map(to_text)

trainer = SFTTrainer(
    model=model,
    processing_class=tokenizer,
    train_dataset=dataset,
    args=SFTConfig(
        dataset_text_field="text",
        max_length=2048,
        per_device_train_batch_size=2,
        gradient_accumulation_steps=4,
        learning_rate=2e-4,
        num_train_epochs=1,
        logging_steps=10,
        optim="adamw_8bit",
        output_dir="outputs",
    ),
)
trainer.train()

model.save_pretrained("qwen-tickets-lora")
tokenizer.save_pretrained("qwen-tickets-lora")
model.save_pretrained_merged("qwen-tickets-merged", tokenizer, save_method="merged_16bit")
```

Calling model.save_pretrained_gguf with the tokenizer and quantization_method set to q4_k_m would instead write a GGUF file ready for llama.cpp or Ollama.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A developer fine-tunes Llama 3.1 8B with QLoRA on a single 24 GB GPU using Unsloth trains for a few hours on 20000 support chats and exports a q4_k_m GGUF file. The model then runs through Ollama on a CPU server for an internal tool. The same run with plain 16 bit LoRA would not fit on that GPU.

---

## 7. Code Implementation

### 7.1 Complete implementation

Unsloth needs a CUDA GPU so the training code above cannot run everywhere. The script below is a runnable calculator that shows where QLoRA's memory savings come from. It counts LoRA parameters for a Llama 3 8B shaped model and compares weight memory at 16 bit and 4 bit.

```python
def lora_params(hidden, intermediate, kv_dim, layers, rank):
    shapes = [
        (hidden, hidden),
        (hidden, kv_dim),
        (hidden, kv_dim),
        (hidden, hidden),
        (hidden, intermediate),
        (hidden, intermediate),
        (intermediate, hidden),
    ]
    per_layer = sum(rank * (fan_in + fan_out) for fan_in, fan_out in shapes)
    return per_layer * layers


def memory_gb(base_params, trainable_params, bits):
    weights = base_params * bits / 8
    adapter_and_optimizer = trainable_params * 16
    return (weights + adapter_and_optimizer) / 1e9


if __name__ == "__main__":
    base = 8.03e9
    trainable = lora_params(hidden=4096, intermediate=14336, kv_dim=1024, layers=32, rank=16)
    print(f"LoRA trainable params: {trainable / 1e6:.1f}M ({trainable / base:.2%} of the model)")
    print(f"LoRA on 16-bit weights: {memory_gb(base, trainable, 16):.1f} GB before activations")
    print(f"QLoRA on 4-bit weights: {memory_gb(base, trainable, 4):.1f} GB before activations")
```

Output:

```text
LoRA trainable params: 41.9M (0.52% of the model)
LoRA on 16-bit weights: 16.7 GB before activations
QLoRA on 4-bit weights: 4.7 GB before activations
```

### 7.2 Code explanation

- lora_params adds rank times (input size plus output size) for the seven projection matrices in each transformer layer: q k v o and the gate up and down MLP layers.
- Llama 3 8B has hidden size 4096 MLP size 14336 a key value size of 1024 (grouped query attention) and 32 layers. At rank 16 that gives about 41.9M trainable parameters.
- memory_gb counts base weights at the given bit width plus about 16 bytes per trainable parameter for the adapter its gradient and Adam states.
- Activations come on top which is where Unsloth's fused kernels and offloaded checkpointing save the most.

### 7.3 Best coding practices

- Import unsloth first in the script before transformers trl or peft.
- Start from the unsloth 4 bit uploads of a model to skip quantising at load time.
- Benchmark one short run with and without Unsloth on your own model and GPU before claiming a speedup.
- Use the model's own chat template for training and inference.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Unsloth itself installed with pip install unsloth on a CUDA machine.
- Hugging Face Transformers PEFT and TRL which Unsloth patches and builds on.
- bitsandbytes for 4 bit loading and llama.cpp tooling for GGUF export.

### 8.2 Frameworks

Unsloth slots into TRL based training code. The model loading line changes and the trainer stays the same which is why it is called a drop in accelerator.

### 8.3 Tools

Free Colab and Kaggle notebooks from the Unsloth team cover common models and tasks. nvidia-smi or torch.cuda.max_memory_allocated show the real memory saving on your run.

### 8.4 When to use each

Use Unsloth for LoRA or QLoRA on one GPU especially on small or free GPUs. Use Accelerate DeepSpeed or Axolotl for large multi GPU jobs. Use plain PEFT when you need an architecture or feature Unsloth does not support well.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Faster LoRA and QLoRA training with lower VRAM on the same GPU.
- Exact computation so results match a normal run up to floating point noise.
- Simple export to merged weights and GGUF.

### 9.2 Drawbacks

- Speedups are largest for popular architectures that have custom kernels.
- Focus on single GPU training. Multi GPU support is newer and less mature than Accelerate or DeepSpeed.
- Requires a supported GPU stack (mainly NVIDIA CUDA) and can lag behind brand new model releases or Transformers versions.

### 9.3 Trade-offs

Unsloth trades some broad model compatibility for significantly better speed and memory efficiency on the models it does support.

### 9.4 Common mistakes

- Importing transformers or trl before unsloth so the patches do not apply and the speedup disappears.
- Assuming a new architecture is optimised without checking Unsloth's model list.
- Mixing incompatible versions of Unsloth Transformers and TRL. Install them together.
- Not benchmarking against a standard setup on the same hardware.

---

## 10. Best Practices

### 10.1 Industry standards

Teams check Unsloth's supported model list and release notes before adopting it for a project and pin the library versions that worked.

### 10.2 Optimization techniques

Combine Unsloth with 4 bit loading and its offloaded gradient checkpointing to fit larger models or longer sequences on limited hardware.

### 10.3 Performance recommendations

Benchmark Unsloth against a standard setup on the actual target hardware to confirm the real speedup before committing to a full training run.

---

## 11. Real Company Usage

### 11.1 Google Gemma

The Unsloth team found and reported several bugs in Google's Gemma release in 2024 such as tokenizer and precision issues and published fixed notebooks.

### 11.2 Hugging Face

Hugging Face's TRL documentation includes an Unsloth integration page showing how to use it with SFTTrainer.

### 11.3 Open model releases

For new open models from Meta Alibaba Google Mistral and DeepSeek Unsloth often publishes 4 bit dynamic quantized versions and GGUF files on the Hugging Face Hub soon after release.

### 11.4 Free notebooks

Unsloth's Colab and Kaggle notebooks let learners fine-tune small models on free T4 GPUs and are widely used in tutorials and courses.

### 11.5 Local inference

GGUF exports from Unsloth run directly in llama.cpp Ollama and LM Studio so a fine-tuned model can be served on a laptop or CPU server.

### 11.6 Reinforcement learning

Unsloth added memory efficient GRPO training through TRL which made reasoning style reinforcement learning possible on a single consumer GPU.

### 11.7 Production architecture

A typical individual developer or small team pipeline uses Unsloth to maximize fine-tuning speed and efficiency on limited hardware budgets.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Fine-tune a small model with Unsloth on a free GPU and compare it with a plain PEFT run.

### 12.2 Step-by-step implementation

1. Run the memory calculator from section 7 for your chosen model to predict whether it fits.
2. Train with the Unsloth script from section 6.2 for 100 steps and note time per step and peak memory.
3. Run the same 100 steps with plain PEFT and TRL and compare speed and memory.
4. Export the better adapter to GGUF and test it in Ollama.

### 12.3 Production-ready approach

A production-ready approach pins Unsloth Transformers and TRL versions together benchmarks on the target GPU evaluates the fine-tuned model on a held out set and exports the format your serving stack needs.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is losing the speedup because unsloth was imported after transformers. Another is an out of memory error from a max_seq_length that is too long for the GPU even with 4 bit weights.

### 13.2 Debugging techniques

Check Unsloth's start up banner which prints the GPU version and whether patches applied. If speed is lower than expected compare with a short plain PEFT run and check whether your model architecture has custom kernels.

### 13.3 Monitoring

Track time per step and torch.cuda.max_memory_allocated during training so you can see the real benefit for your setup.

### 13.4 Logging

Log Unsloth Transformers TRL and PyTorch versions with every run since the kernels depend on all of them.

### 13.5 Security

Download base models only from trusted Hugging Face organisations. Keep Hugging Face tokens in environment variables and out of notebooks you share.

### 13.6 Cost optimization

Fitting a run on a cheaper GPU often saves more money than the speedup itself. QLoRA with Unsloth can move a job from an A100 to a 24 GB card or even a free T4 for small models.

---

## 14. Summary

### 14.1 Key takeaways

- Unsloth speeds up LoRA and QLoRA fine-tuning with fused Triton kernels and hand written backward passes.
- It uses FastLanguageModel for loading and adapters and TRL trainers for training.
- Gains are largest on one GPU with popular architectures and it exports merged and GGUF models.

### 14.2 Important points to remember

- Import unsloth first and pin compatible library versions.
- Benchmark against a standard setup to confirm the speedup.
- The next lesson covers Axolotl a configuration driven framework for fine-tuning workflows.

### 14.3 Quick revision

Unsloth makes LoRA and QLoRA fine-tuning faster and lighter on memory with fused GPU kernels while keeping the usual Transformers PEFT and TRL workflow. The next lesson covers Axolotl a configuration driven framework for fine-tuning workflows.

