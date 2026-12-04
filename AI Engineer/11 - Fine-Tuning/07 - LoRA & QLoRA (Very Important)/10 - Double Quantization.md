# Double Quantization

*AI Engineer › Fine-Tuning › LoRA & QLoRA (Very Important)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/double-quantization

The previous lesson covered NF4 the 4-bit format QLoRA uses for its frozen weights. This lesson covers double quantization. It saves extra memory by quantizing the per block scale values that 4-bit quantization needs.

![4-bit quantized weights with their scale values themselves quantized producing extra memory savings on top of 4-bit](../images/double-quantization/1785863352796-489992054.png)

*This is exactly what double quantization does: it takes the scale values used to quantize weights and quantizes those scale values too saving a little more memory.*

---

## 1. Introduction

### 1.1 What is it?

Double quantization is a second round of quantization applied to the quantization constants. In 4-bit NF4 every block of 64 weights has one absmax scale stored as a 32-bit float. Double quantization stores those scales as 8-bit codes instead and adds a tiny second level scale for every 256 of them.

### 1.2 Why does it exist?

Scales look small but there are a lot of them. One 32-bit scale per 64 weights costs 32 divided by 64 equals 0.5 bits per weight. That is 12.5 percent on top of the 4 bits for the weights themselves. For a 65B model those scales take about 4 GB. Double quantization cuts that overhead to about 0.127 bits per weight.

### 1.3 Why should you learn it?

Double quantization is one of the three ideas of QLoRA together with NF4 and paged optimizers. In practice it is the bnb_4bit_use_double_quant flag you will see in most QLoRA configs. Knowing what it does lets you explain exactly where the memory goes and how much the flag saves.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A shop that sells lakhs of small items does not print a full price label on each one. It prints a short code and keeps one price list per shelf. Double quantization does the same with scales: short 8-bit codes per block and one full precision number per group of blocks.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team trains a 33B model with QLoRA on a 24 GB GPU. Memory is right at the edge and they get out of memory errors at sequence length 2048. Turning on double quantization frees about 1.5 GB with no measurable change in accuracy. That is enough headroom for their target sequence length.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> NF4 compresses the weights themselves. Double quantization compresses the metadata that NF4 needs to turn those 4-bit codes back into real values. Together they bring the full cost close to 4.1 bits per weight.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Quantization constant | The absmax scale stored for each block of weights |
| First level block | 64 weights that share one absmax value |
| Second level block | 256 absmax values that share one 32-bit scale after double quantization |
| Mean centering | Subtracting the average absmax before quantizing so the values sit around zero |
| bnb_4bit_use_double_quant | The BitsAndBytesConfig flag that turns double quantization on |

### 3.2 Fundamental principles

Without double quantization the scale overhead is 32 divided by 64 equals 0.5 bits per weight. With it each block scale takes 8 bits giving 8 divided by 64 equals 0.125 bits. One 32-bit second level scale per 256 blocks adds 32 divided by 16384 which is about 0.002 bits. The total is about 0.127 bits so double quantization saves about 0.373 bits per weight.

![Single quantization storing scale values at full precision compared with double quantization quantizing scale values too](../images/double-quantization/1785863354681-60435624.png)

*This comparison is exactly the extra step double quantization adds on top of standard 4-bit quantization.*

### 3.3 Important components

- The block absmax values from the first quantization which become the input of the second.
- The 8-bit codes that replace each 32-bit absmax value.
- The second level scales and the stored mean which are needed to restore the absmax values.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Quantize weights in blocks of 64 to NF4 and keep one absmax per block.
> - Subtract the mean of all absmax values so they are centred on zero.
> - Group the centred absmax values into blocks of 256 and quantize them to 8 bits with one 32-bit scale per group.
> - At run time restore each absmax from its 8-bit code and then dequantize the NF4 weights as usual.

### 4.2 Internal processing

Absmax values are all positive and sit in a narrow range. Subtracting their mean turns them into small numbers around zero so the 8-bit grid covers them well. The QLoRA paper uses an 8-bit float format with blocks of 256 for this second step. It reported no loss in quality.

![A 4-bit quantized model with per-block scale values those scale values quantized too small additional memory saved](../images/double-quantization/1785863356349-634535052.png)

*This flow is exactly how double quantization squeezes extra savings out of a model already quantized to 4-bit.*

### 4.3 Data flow

The saving per weight is constant at about 0.373 bits. So the total saved grows in direct proportion to the model size. It is about 0.33 GB for a 7B model and about 3 GB for a 65B model. On a big model that is often the last gigabyte or two that decides whether a run fits.

![Extra savings coming from many small blocks each needing a scale and scales adding up across a huge model](../images/double-quantization/1785863358013-18610557.png)

*This is exactly why double quantization matters more for very large models where the number of blocks and thus scale values is large.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A large model loaded with NF4 and double quantization stores packed 4-bit weights. Next to them sit 8-bit absmax codes and a few second level scales. During QLoRA training each layer restores its absmax values and dequantizes its weights to bfloat16 before the matrix multiply.

![A large model quantized to 4-bit with double quantization applied to scales slightly smaller footprint used in a full QLoRA setup](../images/double-quantization/1785863359629-634519460.png)

*This end-to-end view is exactly how double quantization fits as one specific optimization inside the broader QLoRA technique.*

### 5.2 Component interaction

- The next lesson covers memory optimization which looks at all the other places memory goes during training such as activations gradients and optimizer state.
- NF4 from the previous lesson produces the block absmax values that double quantization compresses.
- QLoRA combines NF4 double quantization and LoRA adapters into the standard low memory fine-tuning recipe.

### 5.3 Scalability considerations

The percentage saving is the same at every size: weights go from about 4.5 to about 4.127 bits which is roughly 8 percent less weight memory. The absolute saving grows with the model which is why it matters most on the largest models you can barely fit.

### 5.4 Where it fits in production

Most QLoRA configs simply turn the flag on. The extra dequantization work is small and the accuracy impact is negligible in practice. Some guides leave it off for small models where the saving is only a few hundred megabytes.

---

## 6. Examples

### 6.1 Beginner example

First do the arithmetic. This script computes the scale overhead with and without double quantization and the memory saved for three model sizes.

```python
block, block2 = 64, 256

single = 32 / block
double = 8 / block + 32 / (block * block2)
saved = single - double

print(f"scale overhead without DQ: {single:.3f} bits per weight")
print(f"scale overhead with DQ:    {double:.3f} bits per weight")
print(f"saved:                     {saved:.3f} bits per weight")

for name, params in [("7B", 7e9), ("13B", 13e9), ("65B", 65e9)]:
    print(f"{name:>4s} model saves {params * saved / 8 / 1e9:.2f} GB")
```

```text
scale overhead without DQ: 0.500 bits per weight
scale overhead with DQ:    0.127 bits per weight
saved:                     0.373 bits per weight
  7B model saves 0.33 GB
 13B model saves 0.61 GB
 65B model saves 3.03 GB
```

The 65B result matches the roughly 3 GB saving reported in the QLoRA paper.

### 6.2 Intermediate example

Now quantize real absmax values. The script takes a 4096 by 4096 matrix of normal weights and computes one absmax per 64 weights. It mean centres them and quantizes them to 8 bits in groups of 256. This example uses plain 8-bit integers to keep it simple while bitsandbytes uses an 8-bit float style code.

```python
import torch

torch.manual_seed(0)
weights = torch.randn(4096 * 4096) * 0.02
absmax = weights.view(-1, 64).abs().amax(dim=1)

mean = absmax.mean()
centered = (absmax - mean).view(-1, 256)
scale2 = centered.abs().amax(dim=1, keepdim=True) / 127
codes = torch.round(centered / scale2).to(torch.int8)
restored = (codes.float() * scale2).flatten() + mean

rel_err = ((restored - absmax).abs() / absmax).max().item()
print("absmax values:", absmax.numel())
print("second level scales:", scale2.numel())
print(f"absmax range {absmax.min().item():.4f} to {absmax.max().item():.4f}")
print(f"worst relative error in a restored absmax: {rel_err:.4%}")
```

```text
absmax values: 262144
second level scales: 1024
absmax range 0.0252 to 0.1060
worst relative error in a restored absmax: 0.5514%
```

262144 absmax values now need only 1024 full precision scales. The worst restored absmax is off by about half a percent. That is tiny next to the 4-bit rounding error of the weights themselves.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team fine-tunes a 70B model with QLoRA on a single 80 GB GPU. With double quantization the 4-bit base is about 3 GB smaller. They use that space for a longer sequence length of 4096 instead of 2048 which improves results on their long document task.

---

## 7. Code Implementation

### 7.1 Complete implementation

This script stores a full NF4 layer with and without double quantization. It counts the real bytes of codes and scales and checks that the outputs are almost unchanged. A second snippet shows how to turn the flag on in Transformers on a GPU.

```python
import torch
import torch.nn as nn

NF4 = torch.tensor([-1.0, -0.6962, -0.5251, -0.3949, -0.2844, -0.1848, -0.0911, 0.0,
                    0.0796, 0.1609, 0.2461, 0.3379, 0.4407, 0.5626, 0.7230, 1.0])


class NF4Linear(nn.Module):
    def __init__(self, linear, double_quant=False, block=64, block2=256):
        super().__init__()
        w = linear.weight.detach()
        self.shape = w.shape
        groups = w.reshape(-1, block)
        absmax = groups.abs().amax(dim=1)
        codes = ((groups / absmax[:, None]).unsqueeze(-1) - NF4).abs().argmin(dim=-1)
        codes = codes.flatten().to(torch.uint8)
        self.packed = codes[0::2] | (codes[1::2] << 4)
        self.double_quant = double_quant
        if double_quant:
            self.mean = absmax.mean()
            centered = (absmax - self.mean).view(-1, block2)
            self.scale2 = centered.abs().amax(dim=1, keepdim=True) / 127
            self.absmax_codes = torch.round(centered / self.scale2).to(torch.int8)
        else:
            self.absmax = absmax

    def get_absmax(self):
        if self.double_quant:
            return (self.absmax_codes.float() * self.scale2).flatten() + self.mean
        return self.absmax

    def dequantize(self):
        codes = torch.stack([self.packed & 0x0F, self.packed >> 4], dim=1).long()
        values = NF4[codes].reshape(-1, 64)
        return (values * self.get_absmax()[:, None]).reshape(self.shape)

    def forward(self, x):
        return nn.functional.linear(x, self.dequantize())

    def nbytes(self):
        size = self.packed.numel()
        if self.double_quant:
            return size + self.absmax_codes.numel() + self.scale2.numel() * 4 + 4
        return size + self.absmax.numel() * 4


if __name__ == "__main__":
    torch.manual_seed(0)
    layer = nn.Linear(4096, 4096, bias=False)
    nn.init.normal_(layer.weight, std=0.02)
    x = torch.randn(8, 4096)
    n = layer.weight.numel()

    with torch.no_grad():
        ref = layer(x)
        for dq in (False, True):
            q = NF4Linear(layer, double_quant=dq)
            err = ((ref - q(x)).norm() / ref.norm()).item()
            bits = q.nbytes() * 8 / n
            label = "NF4 + double quant" if dq else "NF4 only"
            print(f"{label:19s} {q.nbytes() / 2**20:.3f} MiB  {bits:.3f} bits per weight  error {err:.4f}")
```

```text
NF4 only            9.000 MiB  4.500 bits per weight  error 0.0920
NF4 + double quant  8.254 MiB  4.127 bits per weight  error 0.0920
```

The snippet below needs a CUDA GPU the bitsandbytes package and access to the model. It loads the same model twice and prints the memory footprint with and without the flag.

```python
import torch
from transformers import AutoModelForCausalLM, BitsAndBytesConfig

model_id = "meta-llama/Llama-3.1-8B"

def load(double_quant):
    config = BitsAndBytesConfig(
        load_in_4bit=True,
        bnb_4bit_quant_type="nf4",
        bnb_4bit_use_double_quant=double_quant,
        bnb_4bit_compute_dtype=torch.bfloat16,
    )
    return AutoModelForCausalLM.from_pretrained(model_id, quantization_config=config, device_map="auto")

for dq in (False, True):
    model = load(dq)
    print(f"double quant {dq}: {model.get_memory_footprint() / 1e9:.2f} GB")
    del model
    torch.cuda.empty_cache()
```

### 7.2 Code explanation

- NF4Linear quantizes weights to NF4 with one absmax per 64 weights exactly as in the previous lesson.
- With double_quant set the absmax values are mean centred split into groups of 256 and stored as int8 codes with one float32 scale per group.
- get_absmax restores the absmax values before dequantize uses them so the forward pass works the same way in both modes.
- The layer drops from 4.5 to about 4.127 bits per weight and the output error stays at 0.0920. You get the saving for free.

### 7.3 Best coding practices

- Turn on bnb_4bit_use_double_quant for large models and memory tight runs.
- Measure the real effect with get_memory_footprint before and after rather than assuming a number.
- Keep the 16-bit checkpoint for merging. Double quantized weights are a training and loading format.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- bitsandbytes: implements double quantization for its 4-bit types and is the backend behind the flag.
- Hugging Face Transformers: BitsAndBytesConfig with bnb_4bit_use_double_quant set to true.
- PEFT and TRL: train LoRA adapters on top of models loaded this way.

### 8.2 Frameworks

QLoRA modes in Axolotl LLaMA-Factory and similar tools turn the flag on through their config files. Unsloth's pre quantized bnb-4bit models on the Hugging Face Hub record it in their quantization config.

### 8.3 Tools

model.get_memory_footprint and torch.cuda.max_memory_allocated show the real effect. Printing model.config.quantization_config shows whether the flag was actually set.

### 8.4 When to use each

Use double quantization for QLoRA on large models or whenever memory is tight. For small models the saving is a few hundred megabytes. It is still worth turning on but will not rescue a run that is badly over budget.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Saves about 0.373 bits per weight which is about 3 GB on a 65B model.
- No measurable accuracy loss in the QLoRA experiments.
- A single flag in the config.

### 9.2 Drawbacks

- The saving is modest compared with going from 16-bit to 4-bit in the first place.
- It adds a small extra dequantization step on every forward pass.
- It only shrinks weight metadata so it does nothing for activations gradients or optimizer state.

### 9.3 Trade-offs

Double quantization trades a tiny bit of extra compute for about 8 percent less weight memory in a 4-bit model. For memory bound QLoRA runs that is usually a good deal.

### 9.4 Common mistakes

- Expecting double quantization to fix an out of memory error caused by activations or a long sequence length.
- Thinking it quantizes the weights a second time. It only quantizes the per block scales.
- Assuming it is on by default. It must be set explicitly in BitsAndBytesConfig.

---

## 10. Best Practices

### 10.1 Industry standards

The reference QLoRA setup in the paper and most public guides uses NF4 double quantization bfloat16 compute and LoRA on all linear layers.

### 10.2 Optimization techniques

Combine double quantization with the techniques in the next lessons: gradient checkpointing paged optimizers and a small micro batch with gradient accumulation. Each one targets a different part of memory.

### 10.3 Performance recommendations

Profile peak memory with the flag on and off on the actual model. Then decide how to spend the freed memory: a bigger batch a longer sequence or a higher LoRA rank.

---

## 11. Real Company Usage

### 11.1 QLoRA paper

The 2023 QLoRA paper introduced double quantization. It reported saving about 0.37 bits per parameter or roughly 3 GB on a 65B model without hurting performance.

### 11.2 bitsandbytes

bitsandbytes implements double quantization for its 4-bit formats. It is the library that runs when Transformers loads a model with the flag set.

### 11.3 Hugging Face Transformers

Transformers documents bnb_4bit_use_double_quant as a way to save additional memory when loading models in 4-bit.

### 11.4 PEFT examples

Hugging Face PEFT and TRL QLoRA examples commonly enable double quantization together with NF4 and bfloat16 compute.

### 11.5 Axolotl

Axolotl QLoRA configs load the base model in 4-bit through bitsandbytes so users get the same NF4 and double quantization options.

### 11.6 Unsloth

Unsloth publishes many 4-bit bitsandbytes models on the Hugging Face Hub for QLoRA. Their saved configs show the quant type and the double quantization setting used.

### 11.7 Production architecture

A typical pipeline sets NF4 and double quantization in one shared config file. It records the measured memory footprint for each base model and uses that number to choose batch size and sequence length for new runs.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a memory calculator for 4-bit models. It takes the number of parameters block sizes and whether double quantization is on. It prints weight memory and scale memory separately and checks the result against NF4Linear on a real layer.

### 12.2 Step-by-step implementation

1. Start from dq1 and turn it into a function that returns weight bytes and scale bytes.
2. Check its answer against NF4Linear.nbytes for several layer shapes.
3. Add the 16-bit embeddings and output head of a real model config to get a full model estimate.
4. Compare your estimate with get_memory_footprint numbers from a GPU run if you have access to one.

### 12.3 Production-ready approach

A production approach keeps the quantization config in version control. It measures memory on the target GPU before long runs and spends the saved memory deliberately.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is turning on double quantization to fix an out of memory error that really comes from activations at a long sequence length. The run still crashes because double quantization only shrank the scales.

### 13.2 Debugging techniques

When memory is still too tight print a memory breakdown. Look at weights optimizer state and activations separately. Use gradient checkpointing a shorter sequence a smaller micro batch or a lower rank depending on which part is largest.

### 13.3 Monitoring

Record peak GPU memory for every run so you can see exactly how much each config change saved.

### 13.4 Logging

Log the quant type double quantization flag compute dtype and library versions for each fine-tuning run.

### 13.5 Security

Load quantized models only from trusted sources and prefer safetensors. Check that the stored quantization config matches what you expect before training on it.

### 13.6 Cost optimization

Freeing 1 to 3 GB can let a run fit on a smaller GPU class or a cheaper cloud instance. On rented hardware that saving repeats every hour of training.

---

## 14. Summary

### 14.1 Key takeaways

- Double quantization quantizes the per block absmax scales of a 4-bit model to 8 bits with one 32-bit scale per 256 blocks.
- It cuts scale overhead from 0.5 to about 0.127 bits per weight saving about 0.373 bits.
- The saving is about 0.33 GB on 7B and 3 GB on 65B with no measurable accuracy loss.

### 14.2 Important points to remember

- It does not touch activations gradients or optimizer state.
- Turn it on with bnb_4bit_use_double_quant set to true together with NF4.
- The next lesson covers memory optimization the broader set of techniques for training under tight memory.

### 14.3 Quick revision

Double quantization compresses the scale values that 4-bit quantization needs and saves about 0.37 bits per weight with no real accuracy cost. It is a standard part of the QLoRA recipe. The next lesson covers memory optimization broader techniques for training under tight memory.

