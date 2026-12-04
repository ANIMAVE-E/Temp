# QLoRA

*AI Engineer › Fine-Tuning › Parameter-Efficient Fine-Tuning (PEFT)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/qlora

The previous lesson covered LoRA adding small trainable matrices to a model. This lesson covers QLoRA that applies this same idea to a compressed lower-memory version of the model instead.

![LoRA's small trainable matrices combined with a quantized base model requiring even less memory](../images/qlora/1785844183182-167933348.png)

*This is exactly what QLoRA does: it combines LoRA with quantization to fine-tune large models using far less memory.*

---

## 1. Introduction

### 1.1 What is it?

QLoRA short for Quantized LoRA stores the frozen base model in 4 bit precision and trains ordinary LoRA adapters on top of it in 16 bit precision. During each forward and backward pass the needed 4 bit weights are turned back into bf16 on the fly for the matrix multiply. It was introduced by Dettmers and colleagues at the University of Washington in 2023.

### 1.2 Why does it exist?

LoRA from the previous lesson removes gradient and optimizer memory but the frozen base model still sits in GPU memory at 16 bits per weight. For a 65B model that alone is about 130 GB. QLoRA shrinks the base to roughly 4 bits per weight so the QLoRA paper could fine-tune a 65B model on a single 48 GB GPU while matching 16 bit fine-tuning quality on its benchmarks.

### 1.3 Why should you learn it?

QLoRA is how most people fine-tune 7B to 70B open models on one rented GPU or even a gaming card. Its settings such as nf4 double quantisation and compute dtype show up in almost every fine-tuning notebook so you need to know what they do.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Compressing a large file before storing it saves space while still keeping the important content usable. QLoRA compresses a model's weights in a similar way saving significant memory while still allowing effective fine-tuning.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants to fine-tune a large language model but only has access to limited memory hardware. QLoRA solves this by compressing the base model first then applying LoRA on top fitting the whole process into much less memory.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a technique like QLoRA fine-tuning very large language models would remain out of reach for anyone without access to high-memory specialized hardware.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| QLoRA | LoRA adapters trained on top of a frozen base model stored in 4 bit |
| Quantization | Storing numbers with fewer bits by mapping them to a small set of levels plus a scale |
| NF4 | 4 bit NormalFloat. Sixteen levels placed to suit normally distributed weights |
| Block-wise scaling | Each block of 64 weights gets its own scale so one outlier does not ruin the whole tensor |
| Double quantization | Quantising the per block scales themselves to save about 0.37 bits per weight |
| Compute dtype | The precision such as bf16 that weights are turned back into for each matrix multiply |
| Paged optimizer | Optimizer states that can spill from GPU to CPU memory during memory spikes |

### 3.2 Fundamental principles

Pretrained weights are roughly normally distributed around zero. NF4 picks its 16 levels so each level covers an equal share of a normal distribution. Each block of 64 weights is divided by its largest absolute value then every weight is replaced by the index of the nearest level. Only the 4 bit indices and one scale per block are stored. The LoRA matrices are never quantised and gradients flow through the dequantised weights into them.

![A pretrained model at full precision having its weights compressed through quantization then small trainable LoRA matrices being added on top](../images/qlora/1785776036273-58543926.png)

*This combination compression followed by small trainable additions is exactly what makes QLoRA so memory efficient compared to LoRA alone.*

### 3.3 Important components

- A frozen base model stored in NF4 with block-wise scales.
- LoRA adapters from the previous lesson kept in 16 bit and trained normally.
- A compute dtype usually bf16 used for every matrix multiply.
- Paged optimizers that avoid out of memory crashes on long sequences.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Load a pretrained model and compress its weights to lower precision through quantization.
> - Freeze this compressed base model exactly as LoRA freezes the base model in the previous lesson.
> - Add small trainable LoRA matrices on top of the compressed model.
> - Train only these small LoRA matrices keeping the compressed base model unchanged.

### 4.2 Internal processing

For each layer the 4 bit codes and scales are dequantised to bf16 right before the matrix multiply and thrown away afterwards so only the compact form stays in memory. The LoRA branch runs in bf16 as in plain LoRA. This extra dequantise step makes QLoRA training somewhat slower per step than LoRA on a 16 bit base.

### 4.3 Data flow

Input activations flow into each layer. The layer's NF4 weights are dequantised to bf16 and multiplied with the input. In parallel the LoRA branch computes its small update. The two results are added. In the backward pass gradients pass through the dequantised weights but only the LoRA matrices are updated.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

With LoRA alone the base model stays at full memory size. With QLoRA the base model gets compressed plus small LoRA matrices are added. QLoRA uses far less memory overall.

![LoRA alone keeping the base model at full memory size and QLoRA compressing the base model plus adding small LoRA matrices using far less memory overall](../images/qlora/1785776037593-56184206.png)

*This additional memory savings is exactly what QLoRA adds on top of the LoRA technique covered in the previous lesson.*

### 5.2 Component interaction

- QLoRA reuses LoRA from the previous lesson unchanged and only changes how the frozen base is stored.
- It relies on the quantization ideas from the earlier ANN Search Mathematics module applied to model weights.
- Prefix tuning in the next lesson is a different parameter efficient method that trains extra key and value vectors instead of weight updates.

### 5.3 Scalability considerations

The base model shrinks by about 3.9 times. A 7B model drops from about 14 GB to under 4 GB and a 65B model from about 130 GB to about 34 GB before adapters activations and optimizer states. Activations still grow with batch size and sequence length so gradient checkpointing is usually switched on as well.

### 5.4 Where it fits in production

QLoRA is used for the training step. For serving teams usually either keep the adapter on a 4 bit base or merge the adapter into a 16 bit copy of the base model and then quantise again with a serving friendly format.

---

## 6. Examples

### 6.1 Beginner example

This NumPy example quantises 262144 normally distributed weights in blocks of 64 with two sets of 16 levels. One set is evenly spaced like plain 4 bit integers and the other is the NF4 set used by QLoRA.

```python
import numpy as np

NF4 = np.array([
    -1.0, -0.6961928, -0.5250731, -0.3949175, -0.2844414, -0.1847734, -0.0910500, 0.0,
    0.0795803, 0.1609302, 0.2461123, 0.3379152, 0.4407098, 0.5626170, 0.7229568, 1.0,
])
INT4 = np.linspace(-1, 1, 16)

def quantize_blockwise(weights, levels, block_size=64):
    blocks = weights.reshape(-1, block_size)
    absmax = np.abs(blocks).max(axis=1, keepdims=True)
    normalised = blocks / absmax
    codes = np.abs(normalised[..., None] - levels).argmin(axis=-1)
    restored = levels[codes] * absmax
    return codes.astype(np.uint8), absmax, restored.reshape(weights.shape)

rng = np.random.default_rng(0)
weights = rng.normal(0, 0.02, size=4096 * 64).astype(np.float32)

for name, levels in [("uniform 4 bit", INT4), ("NF4", NF4)]:
    codes, absmax, restored = quantize_blockwise(weights, levels)
    error = np.abs(weights - restored).mean()
    print(f"{name}: mean abs error {error:.6f}, distinct codes used {len(np.unique(codes))}")

bits_per_weight = 4 + 32 / 64
print(f"storage: 16 bits per weight in bf16 vs about {bits_per_weight} bits with 4 bit codes and one fp32 scale per 64 weights")
```

```text
uniform 4 bit: mean abs error 0.001712, distinct codes used 16
NF4: mean abs error 0.001457, distinct codes used 16
storage: 16 bits per weight in bf16 vs about 4.5 bits with 4 bit codes and one fp32 scale per 64 weights
```

NF4 has about 15 percent lower error than evenly spaced levels because more of its levels sit near zero where most weights are. The fp32 scale per block adds 0.5 bits per weight. Double quantization stores those scales in 8 bits with a second small scale which cuts the overhead to about 0.127 bits so the total is about 4.127 bits per weight.

### 6.2 Intermediate example

Using about 4.127 bits per weight you can estimate how much GPU memory the frozen base needs under LoRA and under QLoRA.

```python
def base_memory_gb(num_params, bits_per_weight):
    return num_params * bits_per_weight / 8 / 1e9

for name, params in [("7B", 7e9), ("13B", 13e9), ("65B", 65e9)]:
    lora_base = base_memory_gb(params, 16)
    qlora_base = base_memory_gb(params, 4.127)
    print(f"{name}: LoRA base in bf16 ~{lora_base:.1f} GB, QLoRA base in NF4 ~{qlora_base:.1f} GB")
```

```text
7B: LoRA base in bf16 ~14.0 GB, QLoRA base in NF4 ~3.6 GB
13B: LoRA base in bf16 ~26.0 GB, QLoRA base in NF4 ~6.7 GB
65B: LoRA base in bf16 ~130.0 GB, QLoRA base in NF4 ~33.5 GB
```

Add a few GB for adapters optimizer states and activations. That is why a 7B QLoRA run fits on a 16 GB or 24 GB GPU and a 65B run fits on a single 48 GB GPU as the QLoRA paper showed.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> The QLoRA authors used their method to train the Guanaco family of chat models. Their 65B Guanaco was fine-tuned on a single 48 GB GPU in about 24 hours and reached about 99 percent of ChatGPT's score on the Vicuna benchmark used in the paper.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete QLoRA setup for a small modern instruct model. It needs an NVIDIA GPU with CUDA and the bitsandbytes package because that is where 4 bit training is best supported. After this you train with the same Trainer or TRL SFTTrainer code as in the LoRA lesson.

```python
import torch
from peft import LoraConfig, get_peft_model, prepare_model_for_kbit_training
from transformers import AutoModelForCausalLM, AutoTokenizer, BitsAndBytesConfig

model_id = "Qwen/Qwen2.5-0.5B-Instruct"

bnb_config = BitsAndBytesConfig(
    load_in_4bit=True,
    bnb_4bit_quant_type="nf4",
    bnb_4bit_use_double_quant=True,
    bnb_4bit_compute_dtype=torch.bfloat16,
)

tokenizer = AutoTokenizer.from_pretrained(model_id)
model = AutoModelForCausalLM.from_pretrained(
    model_id,
    quantization_config=bnb_config,
    device_map="auto",
)
model = prepare_model_for_kbit_training(model)

lora_config = LoraConfig(
    r=16,
    lora_alpha=32,
    lora_dropout=0.05,
    target_modules=["q_proj", "k_proj", "v_proj", "o_proj", "gate_proj", "up_proj", "down_proj"],
    task_type="CAUSAL_LM",
)
model = get_peft_model(model, lora_config)
model.print_trainable_parameters()
print(f"memory footprint: {model.get_memory_footprint() / 1e9:.2f} GB")
```

On a CUDA GPU the first printed line reports 8,798,208 trainable parameters which is about 1.75 percent of the model. That count does not depend on quantization because the LoRA matrices stay in 16 bit.

### 7.2 Code explanation

- bnb_4bit_quant_type="nf4" selects NormalFloat 4. Leaving it out gives the default fp4 type which is not what the QLoRA paper uses.
- bnb_4bit_use_double_quant=True quantises the block scales as well and saves about 0.37 bits per weight.
- bnb_4bit_compute_dtype=torch.bfloat16 sets the precision for each dequantised matrix multiply. Without it computation is slower and less stable.
- prepare_model_for_kbit_training freezes the base casts layer norms to fp32 for stability and turns on gradient checkpointing.
- Targeting all attention and MLP projections follows the QLoRA paper which found that adapting every linear layer was needed to match full 16 bit fine-tuning.
- The earlier version of this code used only load_in_4bit=True on GPT-2 which silently used fp4 without double quantization or a bf16 compute dtype.

### 7.3 Best coding practices

- Always set nf4 double quantization and a bf16 compute dtype on GPUs that support bf16.
- Call prepare_model_for_kbit_training before get_peft_model.
- Use a paged optimizer such as optim="paged_adamw_8bit" in TrainingArguments to survive memory spikes.
- Evaluate the final model in the same precision you plan to serve it in.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- bitsandbytes which implements NF4 storage double quantization and paged optimizers.
- Hugging Face Transformers whose BitsAndBytesConfig loads models in 4 bit.
- Hugging Face PEFT for the LoRA adapters and prepare_model_for_kbit_training.
- TRL Unsloth and Axolotl which wrap QLoRA training into ready recipes.

### 8.2 Frameworks

Fine-tuning frameworks such as Axolotl and LLaMA-Factory expose QLoRA as a config switch such as load_in_4bit together with adapter: qlora. Unsloth adds custom kernels that make QLoRA training faster and use less memory on NVIDIA GPUs.

### 8.3 Tools

Use model.get_memory_footprint to see the size of the loaded model and torch.cuda.max_memory_allocated during training to see the true peak including activations.

### 8.4 When to use each

Use QLoRA when the 16 bit base model does not fit in your GPU memory for LoRA. Use plain LoRA when it does fit because it trains faster and avoids quantisation error in the base.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Dramatically reduces memory requirements compared to standard LoRA or full fine-tuning.
- Makes fine-tuning very large models accessible on more modest hardware.

### 9.2 Drawbacks

- Each step is slower than LoRA because weights are dequantised on every forward and backward pass.
- 4 bit training is best supported on NVIDIA CUDA GPUs.
- Merging an adapter into a 4 bit base is lossy so merging is usually done into a 16 bit copy of the base.

### 9.3 Trade-offs

QLoRA trades some training speed and a small amount of base model precision for about four times less memory for the frozen weights. The QLoRA paper found that with NF4 and adapters on all linear layers the final quality matched 16 bit LoRA and full fine-tuning on its benchmarks.

### 9.4 Common mistakes

- Using load_in_4bit=True alone and getting fp4 with no double quantization.
- Skipping prepare_model_for_kbit_training and getting unstable or very slow training.
- Targeting only attention layers when the task needs adapters on all linear layers.
- Merging the adapter directly into the 4 bit weights and losing quality.

---

## 10. Best Practices

### 10.1 Industry standards

The common recipe is NF4 with double quantization a bf16 compute dtype LoRA on all linear layers r between 16 and 64 and a paged 8 bit AdamW optimizer.

### 10.2 Optimization techniques

Turn on gradient checkpointing pack short examples together to reduce padding and tune the per device batch size together with gradient accumulation to fill the GPU without running out of memory.

### 10.3 Performance recommendations

Compare QLoRA against standard LoRA on available hardware to confirm the memory savings are actually needed for the target use case.

---

## 11. Real Company Usage

### 11.1 Google

Google's Gemma documentation includes a guide for fine-tuning Gemma with Hugging Face Transformers and QLoRA.

### 11.2 University of Washington

QLoRA was published in 2023 by Tim Dettmers Artidoro Pagnoni Ari Holtzman and Luke Zettlemoyer at the University of Washington together with the Guanaco models.

### 11.3 Meta

Meta's Llama recipes for fine-tuning include options to load the base model in 4 bit for parameter efficient fine-tuning on smaller GPUs.

### 11.4 Hugging Face

Hugging Face integrated bitsandbytes 4 bit loading into Transformers and PEFT when QLoRA was released which made QLoRA a few lines of configuration for any supported model.

### 11.5 Amazon

AWS has published SageMaker examples that fine-tune open models with QLoRA using the Hugging Face libraries on single GPU instances.

### 11.6 Microsoft

Microsoft's Olive model optimisation toolkit includes LoRA and QLoRA fine-tuning steps in its workflows.

### 11.7 Production architecture

A typical setup trains a QLoRA adapter on one GPU stores the adapter in a model registry then merges it into a 16 bit base for evaluation and serving or keeps it separate on a quantised base when many adapters share one model.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Fine-tune a large language model using QLoRA and measure how much memory it saves compared to standard LoRA.

### 12.2 Step-by-step implementation

1. Load a pretrained model with quantization enabled.
2. Add small trainable LoRA matrices on top of this quantized model.
3. Fine-tune the model on a task-specific dataset tracking memory usage.
4. Compare memory usage and performance against standard LoRA fine-tuning.

### 12.3 Production-ready approach

A production-ready approach validates numeric stability carefully before relying on QLoRA for a critical production-facing fine-tuning workflow.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are an import error because bitsandbytes is missing or was built without GPU support and errors about bf16 on older GPUs that only support fp16. In the second case set the compute dtype to torch.float16.

### 13.2 Debugging techniques

If the loss becomes NaN check that prepare_model_for_kbit_training was called and try fp16 or bf16 compute consistently. If memory runs out lower the batch size turn on gradient checkpointing and use a paged optimizer before lowering the rank.

### 13.3 Monitoring

Monitor both training stability and memory usage throughout a QLoRA fine-tuning run.

### 13.4 Logging

Log the quantization configuration and LoRA settings used for each QLoRA fine-tuning run for reproducibility.

### 13.5 Security

Verify quantized model checkpoints come from trusted sources before use just as with any pretrained model.

### 13.6 Cost optimization

QLoRA's reduced memory footprint often allows using significantly cheaper hardware for fine-tuning very large models.

---

## 14. Summary

### 14.1 Key takeaways

- QLoRA combines quantization with LoRA for even greater memory efficiency.
- It makes fine-tuning very large models possible on much more modest hardware.
- It requires careful configuration to maintain training stability.

### 14.2 Important points to remember

- QLoRA stores the base in NF4 at about 4.127 bits per weight with double quantization.
- LoRA adapters and computation stay in 16 bit.
- Set nf4 double quantization and a compute dtype explicitly.
- The next lesson covers prefix tuning which trains extra key and value vectors at every layer instead of weight updates.

### 14.3 Quick revision

QLoRA keeps the frozen base model in 4 bit NF4 with block-wise scales and trains 16 bit LoRA adapters on top which cuts base model memory by about four times. The next lesson covers prefix tuning a different parameter efficient technique that trains a small set of extra key and value vectors at every layer rather than weight updates.

