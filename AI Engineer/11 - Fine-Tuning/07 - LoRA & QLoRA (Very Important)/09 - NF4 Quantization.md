# NF4 Quantization

*AI Engineer › Fine-Tuning › LoRA & QLoRA (Very Important)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/nf4-quantization

The previous lesson covered 4-bit quantization: 16 levels with one scale per small block. This lesson covers NF4 or 4-bit NormalFloat. It is a 4-bit format whose 16 levels are placed to match the bell shaped way neural network weights are spread.

![A neural network weight distribution with NF4 buckets matched to that shape producing a more accurate 4-bit representation](../images/nf4-quantization/1785863265564-627283399.png)

*This is exactly what NF4 does: it places its 16 buckets to match the actual shape of neural network weight distributions rather than spacing them evenly.*

---

## 1. Introduction

### 1.1 What is it?

NF4 is a 4-bit data type introduced in the QLoRA paper. Each block of 64 weights is divided by its largest absolute value so all values fall between minus 1 and 1. Each value is then stored as the index of the nearest of 16 fixed levels. Those levels come from the quantiles of a standard normal distribution so more of them sit near zero where most weights are.

### 1.2 Why does it exist?

Trained weights in a block are roughly normally distributed around zero. Most values are small and only a few are large. Evenly spaced INT4 levels give the rare large values as many levels as the crowded middle. NF4 moves levels towards the middle so each level is used about equally often. That lowers the average rounding error for the same 4 bits.

### 1.3 Why should you learn it?

NF4 is the format QLoRA uses for its frozen base model. It is the value you set in bnb_4bit_quant_type for almost every QLoRA run. Knowing why it works also tells you when it does not: weights that are not bell shaped.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A tailor who stitches school uniforms keeps many sizes around the most common chest sizes and only a few very small or very large ones. That fits most students well with the same number of sizes. NF4 keeps more levels where weights are common and fewer at the extremes.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team fine-tunes a 7B model with QLoRA on a 16 GB GPU. With the default FP4 type their validation loss is noticeably worse than a 16-bit LoRA run. Switching bnb_4bit_quant_type to nf4 closes most of that gap at exactly the same memory. They change one string and get better accuracy for free.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The previous lesson showed that with only 16 levels where you place them matters a lot. NF4 answers that question for neural network weights using their typical distribution instead of an even grid.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| NF4 | 4-bit NormalFloat: 16 fixed levels between minus 1 and 1 placed at normal distribution quantiles |
| Quantile | A point that splits a distribution into equal probability parts such as the median |
| Quantile quantization | Choosing levels so each level is used by about the same share of values |
| Absmax normalisation | Dividing a block by its largest absolute value so it fits in minus 1 to 1 |
| Uniform INT4 | 16 evenly spaced levels which suit evenly spread values |
| FP4 | A tiny 4-bit floating point format and the bitsandbytes default 4-bit type |

### 3.2 Fundamental principles

Uniform INT4 spaces levels evenly across the range. NF4 puts 10 of its 16 levels between minus 0.5 and 0.5 where most normalised weights fall. NF4 also has an exact zero and is slightly asymmetric: 8 positive levels including 1.0 and 7 negative levels including minus 1.0. That way all 16 codes are used and zero stays exact.

![Uniform 4-bit with equal spacing between all buckets compared with NF4 concentrating buckets where weights actually cluster](../images/nf4-quantization/1785863267631-717468846.png)

*This comparison is exactly why NF4 outperforms plain uniform 4-bit quantization for typical neural network weights.*

### 3.3 Important components

- The 16 NF4 levels which are fixed constants shared by every block and every model.
- The per block absmax value which scales the levels to each block's real range.
- The lookup step: each weight stores a 4-bit index into the level table not a number on an even grid.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Split each weight matrix into blocks of 64.
> - Divide each block by its absmax so values lie in minus 1 to 1.
> - Replace each value with the index of the nearest NF4 level.
> - At run time look up each level multiply by the block absmax and compute in bfloat16.

### 4.2 Internal processing

The levels are built from the standard normal distribution. The QLoRA paper takes evenly spaced probabilities and maps them through the inverse normal CDF to get 8 positive and 7 negative quantiles. It adds zero and divides everything by the largest value so the table runs from minus 1 to 1. The result is a fixed list of 16 numbers stored inside bitsandbytes.

![Typical neural network weights clustering near zero NF4 placing more buckets near that cluster better accuracy than uniform 4-bit](../images/nf4-quantization/1785863269232-331387671.png)

*This flow is exactly why NF4 was designed specifically around how neural network weights actually look rather than a generic numeric range.*

### 4.3 Data flow

Trained weights are close to normal because of how networks are initialised and trained. Many small updates pile up on top of random normal starting values. After dividing by the block absmax the shape is still bell like. That is the assumption NF4 relies on. The QLoRA paper describes NF4 as information theoretically optimal for normally distributed data.

![Weights clustering near zero as common in trained neural networks following a roughly bell-shaped distribution](../images/nf4-quantization/1785863270951-243757709.png)

*This is exactly the statistical pattern that motivated NF4's specific bucket placement design.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A 16-bit pretrained checkpoint is loaded with bnb_4bit_quant_type set to nf4. Every linear layer is stored as NF4 codes plus block absmax values. During QLoRA training the layers dequantize to bfloat16 for each matrix multiply while LoRA adapters learn on top.

![Pretrained model weights going through NF4 quantization producing a highly accurate 4-bit representation used as QLoRA base weights](../images/nf4-quantization/1785863272551-12405325.png)

*This end-to-end view is exactly how NF4 fits into QLoRA providing the accurate frozen base that low rank adapters then train on top of.*

### 5.2 Component interaction

- The next lesson covers double quantization which compresses the block absmax values that NF4 needs.
- 4-bit quantization from the previous lesson supplied block scales and packing. NF4 only changes where the 16 levels sit.
- QLoRA combines NF4 storage double quantization and LoRA adapters. A later interview lesson revisits why QLoRA uses NF4.

### 5.3 Scalability considerations

NF4 costs exactly the same memory as any other 4-bit format with the same block size. The level table is 16 numbers shared by the whole model. So the accuracy gain comes with no memory cost at any model size.

### 5.4 Where it fits in production

NF4 is the standard choice for QLoRA training and for loading models in 4-bit with bitsandbytes. For serving many teams instead use calibrated formats such as AWQ or GPTQ which are built for fast inference kernels.

---

## 6. Examples

### 6.1 Beginner example

Build the NF4 table yourself from the normal distribution using the method from the QLoRA paper and compare it with 16 evenly spaced levels.

```python
import numpy as np
from scipy.stats import norm

offset = 0.9677
positive = norm.ppf(np.linspace(offset, 0.5, 9)[:-1])
negative = -norm.ppf(np.linspace(offset, 0.5, 8)[:-1])
levels = np.sort(np.concatenate([positive, [0.0], negative]))
levels = levels / levels.max()

uniform = np.linspace(-1, 1, 16)

print("NF4     ", np.round(levels, 4).tolist())
print("uniform ", np.round(uniform, 4).tolist())
print("NF4 levels inside [-0.5, 0.5]:", int((np.abs(levels) <= 0.5).sum()))
print("uniform levels inside [-0.5, 0.5]:", int((np.abs(uniform) <= 0.5).sum()))
```

```text
NF4      [-1.0, -0.6962, -0.5251, -0.3949, -0.2845, -0.1848, -0.0911, 0.0, 0.0796, 0.1609, 0.2461, 0.3379, 0.4407, 0.5626, 0.723, 1.0]
uniform  [-1.0, -0.8667, -0.7333, -0.6, -0.4667, -0.3333, -0.2, -0.0667, 0.0667, 0.2, 0.3333, 0.4667, 0.6, 0.7333, 0.8667, 1.0]
NF4 levels inside [-0.5, 0.5]: 10
uniform levels inside [-0.5, 0.5]: 8
```

The NF4 values match the table in bitsandbytes. NF4 packs levels close together near zero and spreads them out near minus 1 and 1. It also includes an exact 0.0 which the even grid does not.

### 6.2 Intermediate example

Now measure the rounding error of evenly spaced INT4 levels and NF4 levels with blocks of 64. One test uses normally distributed weights and one uses uniformly spread weights.

```python
import torch

NF4 = torch.tensor([-1.0, -0.6962, -0.5251, -0.3949, -0.2844, -0.1848, -0.0911, 0.0,
                    0.0796, 0.1609, 0.2461, 0.3379, 0.4407, 0.5626, 0.7230, 1.0])
INT4 = torch.arange(-7, 8) / 7


def quantize(w, levels, block=64):
    groups = w.view(-1, block)
    absmax = groups.abs().amax(dim=1, keepdim=True)
    normed = groups / absmax
    idx = (normed.unsqueeze(-1) - levels).abs().argmin(dim=-1)
    return (levels[idx] * absmax).view_as(w)


def rms(a, b):
    return (a - b).pow(2).mean().sqrt().item()


torch.manual_seed(0)
normal_w = torch.randn(64 * 2000) * 0.02
uniform_w = (torch.rand(64 * 2000) * 2 - 1) * 0.02

for name, w in [("normal weights", normal_w), ("uniform weights", uniform_w)]:
    e_int4 = rms(w, quantize(w, INT4))
    e_nf4 = rms(w, quantize(w, NF4))
    print(f"{name:16s} INT4 {e_int4:.6f}  NF4 {e_nf4:.6f}  NF4/INT4 {e_nf4 / e_int4:.2f}")
```

```text
normal weights   INT4 0.002155  NF4 0.001844  NF4/INT4 0.86
uniform weights  INT4 0.000806  NF4 0.001051  NF4/INT4 1.30
```

On normal weights NF4 has about 14 percent less error than INT4. On uniform weights it is 30 percent worse. NF4 is not magic. It wins because real weights are bell shaped.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team runs QLoRA on Llama 3.1 8B with bnb_4bit_quant_type set to nf4 bfloat16 compute and all-linear LoRA at rank 16. The 4-bit base takes about 6 GB because the embeddings and output head stay in 16-bit. Training fits on a single 24 GB GPU with room for a useful batch. Their earlier FP4 run trained on the same GPU but scored lower on their evaluation set.

---

## 7. Code Implementation

### 7.1 Complete implementation

This script implements 4-bit storage with a lookup table. The same class stores either INT4 or NF4 levels so you can compare them on one realistic layer. A second snippet shows the real QLoRA loading code for a GPU.

```python
import torch
import torch.nn as nn

NF4 = torch.tensor([-1.0, -0.6962, -0.5251, -0.3949, -0.2844, -0.1848, -0.0911, 0.0,
                    0.0796, 0.1609, 0.2461, 0.3379, 0.4407, 0.5626, 0.7230, 1.0])
INT4 = torch.arange(-8, 8) / 7


class LookupLinear4bit(nn.Module):
    def __init__(self, linear, levels, block_size=64):
        super().__init__()
        w = linear.weight.detach()
        self.shape = w.shape
        self.register_buffer("levels", levels)
        groups = w.reshape(-1, block_size)
        absmax = groups.abs().amax(dim=1, keepdim=True).clamp(min=1e-8)
        codes = ((groups / absmax).unsqueeze(-1) - levels).abs().argmin(dim=-1)
        codes = codes.flatten().to(torch.uint8)
        self.register_buffer("packed", codes[0::2] | (codes[1::2] << 4))
        self.register_buffer("absmax", absmax.float())
        self.bias = linear.bias

    def dequantize(self):
        codes = torch.stack([self.packed & 0x0F, self.packed >> 4], dim=1).long()
        values = self.levels[codes].reshape(self.absmax.shape[0], -1)
        return (values * self.absmax).reshape(self.shape)

    def forward(self, x):
        return nn.functional.linear(x, self.dequantize(), self.bias)


if __name__ == "__main__":
    torch.manual_seed(0)
    layer = nn.Linear(4096, 4096, bias=False)
    nn.init.normal_(layer.weight, std=0.02)
    x = torch.randn(8, 4096)

    with torch.no_grad():
        ref = layer(x)
        for name, levels in [("INT4", INT4), ("NF4", NF4)]:
            q_layer = LookupLinear4bit(layer, levels)
            err = ((ref - q_layer(x)).norm() / ref.norm()).item()
            used = torch.unique(torch.cat([q_layer.packed & 0x0F, q_layer.packed >> 4])).numel()
            print(f"{name:5s} relative output error {err:.3f}  codes used {used} of 16")
```

```text
INT4  relative output error 0.108  codes used 15 of 16
NF4   relative output error 0.092  codes used 16 of 16
```

The snippet below is how NF4 is used in practice. It needs a CUDA GPU the bitsandbytes package and access to the model on the Hugging Face Hub. prepare_model_for_kbit_training readies the 4-bit model for training before the LoRA adapters are added.

```python
import torch
from transformers import AutoModelForCausalLM, BitsAndBytesConfig
from peft import LoraConfig, get_peft_model, prepare_model_for_kbit_training

model_id = "meta-llama/Llama-3.1-8B"

bnb_config = BitsAndBytesConfig(
    load_in_4bit=True,
    bnb_4bit_quant_type="nf4",
    bnb_4bit_compute_dtype=torch.bfloat16,
)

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
    target_modules="all-linear",
    task_type="CAUSAL_LM",
)
model = get_peft_model(model, lora_config)
model.print_trainable_parameters()
print(f"Memory footprint: {model.get_memory_footprint() / 1e9:.1f} GB")
```

### 7.2 Code explanation

- LookupLinear4bit normalises each block of 64 by its absmax and stores the index of the nearest level as a 4-bit code. Two codes go in each byte.
- dequantize looks up each code in the level table and multiplies by the block absmax. That is exactly what bitsandbytes does for NF4.
- INT4 here uses the codes minus 8 to 7 divided by 7. Absmax scaling never reaches minus 8 so only 15 codes are used. NF4 uses all 16.
- On a layer with normally distributed weights NF4 lowers the relative output error from 0.108 to 0.092 at the same size.

### 7.3 Best coding practices

- Set bnb_4bit_quant_type to nf4 explicitly because the bitsandbytes default is fp4.
- Pair NF4 with bnb_4bit_compute_dtype set to torch.bfloat16 on GPUs that support it.
- Check the weight distribution of unusual models. If weights are far from normal compare NF4 with other formats on real outputs.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- bitsandbytes: the reference NF4 implementation with CUDA kernels used by Transformers when load_in_4bit is set.
- Hugging Face Transformers: BitsAndBytesConfig with bnb_4bit_quant_type nf4 or fp4.
- PEFT and TRL: train LoRA adapters on NF4 models with prepare_model_for_kbit_training and SFTTrainer.

### 8.2 Frameworks

Fine-tuning tools such as Axolotl Unsloth and LLaMA-Factory use NF4 for their QLoRA modes. Unsloth also publishes ready made 4-bit bitsandbytes versions of popular models on the Hugging Face Hub.

### 8.3 Tools

A histogram of a layer's weights after dividing by block absmax shows whether the normal assumption holds. model.get_memory_footprint confirms the 4-bit size after loading.

### 8.4 When to use each

Use NF4 for QLoRA and for bitsandbytes 4-bit loading of standard transformer weights. Use FP4 only if you have measured that it works better for your model. For fast serving use AWQ GPTQ or GGUF instead of bitsandbytes.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Lower rounding error than evenly spaced 4-bit on bell shaped weights at zero memory cost.
- Exact zero and all 16 codes used.
- A one word change in the config with wide library support.

### 9.2 Drawbacks

- It assumes roughly normal weights. Uniform or very skewed data can quantize worse than with INT4.
- It is mainly a bitsandbytes format and most fast serving engines prefer other 4-bit formats.
- It still needs block absmax values which cost extra memory unless double quantization is used.

### 9.3 Trade-offs

NF4 trades a lookup table instead of simple integer math for better accuracy on typical weights. For QLoRA that trade is almost always worth it.

### 9.4 Common mistakes

- Forgetting to set nf4 and silently training on the fp4 default.
- Thinking NF4 removes quantization error. It only spreads the error better.
- Using NF4 bitsandbytes models for high throughput serving without benchmarking against AWQ or GPTQ.

---

## 10. Best Practices

### 10.1 Industry standards

The usual QLoRA recipe from the paper is NF4 storage double quantization bfloat16 compute and LoRA on all linear layers. Most open source fine-tuning guides start from exactly this config.

### 10.2 Optimization techniques

Combine NF4 with double quantization from the next lesson to save about another 0.37 bits per weight. Keep the block size at the default 64 unless you have measured a reason to change it.

### 10.3 Performance recommendations

Compare an NF4 QLoRA run against a short 16-bit LoRA run on a small slice of data. If the gap is small NF4 is doing its job.

---

## 11. Real Company Usage

### 11.1 QLoRA paper

The 2023 QLoRA paper from the University of Washington introduced NF4. It showed that NF4 gave better perplexity and benchmark accuracy than FP4 and INT4 at the same size.

### 11.2 bitsandbytes

bitsandbytes ships the NF4 table and CUDA kernels. It is the library behind load_in_4bit in Transformers.

### 11.3 Hugging Face Transformers

Transformers exposes NF4 through BitsAndBytesConfig. Its documentation recommends nf4 for training 4-bit base models.

### 11.4 Guanaco models

The QLoRA authors released the Guanaco chatbot models. They were fine-tuned with NF4 QLoRA including a 65B version trained on a single 48 GB GPU in about a day.

### 11.5 Unsloth

Unsloth publishes many pre quantized bnb-4bit model versions on the Hugging Face Hub for fast QLoRA fine-tuning.

### 11.6 Axolotl

Axolotl enables NF4 QLoRA with load_in_4bit and adapter set to qlora in its YAML config.

### 11.7 Production architecture

A typical pipeline loads the base in NF4 trains LoRA adapters and evaluates them. It then reloads the base in bfloat16 to merge the adapter before building the serving artifact.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build an NF4 versus INT4 comparison on a real small model. Plot one layer's weight histogram and quantize every linear layer both ways. Compare the outputs.

### 12.2 Step-by-step implementation

1. Generate the NF4 table with nf1 and check it against the values in this lesson.
2. Reuse LookupLinear4bit to replace all linear layers of a tiny Llama model with INT4 and then with NF4.
3. Measure logit drift and top token agreement for both against the original model.
4. Plot a weight histogram after absmax normalisation and mark the NF4 levels on it.

### 12.3 Production-ready approach

A production approach loads models in NF4 through bitsandbytes for QLoRA and keeps the 16-bit checkpoint for merging. It records the quant type compute dtype and double quantization setting with every run.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a config without bnb_4bit_quant_type which leaves the default fp4. Training still runs so nobody notices until quality is lower than expected.

### 13.2 Debugging techniques

Print model.config.quantization_config after loading and confirm it shows nf4. If quality is still poor compare against 8-bit or 16-bit to see how much comes from quantization at all.

### 13.3 Monitoring

Track evaluation scores for NF4 trained adapters against a 16-bit baseline so you can spot when quantization starts to hurt on new data or new base models.

### 13.4 Logging

Log the full quantization config including quant type compute dtype and double quantization with every training run.

### 13.5 Security

Load base models and pre quantized checkpoints only from trusted publishers and verify their configs match what you expect.

### 13.6 Cost optimization

Switching from FP4 to NF4 costs nothing in memory or money. It is one of the cheapest accuracy improvements available in a QLoRA setup.

---

## 14. Summary

### 14.1 Key takeaways

- NF4 is a 4-bit format with 16 fixed levels at normal distribution quantiles scaled per block of 64.
- It puts more levels near zero where most weights are and keeps an exact zero.
- It beats evenly spaced INT4 on bell shaped weights at the same size and is the QLoRA standard.

### 14.2 Important points to remember

- Set bnb_4bit_quant_type to nf4 because bitsandbytes defaults to fp4.
- NF4 helps because weights are roughly normal and it can lose on other distributions.
- The next lesson covers double quantization compressing the block absmax values themselves.

### 14.3 Quick revision

NF4 places its 16 levels where neural network weights actually cluster which gives lower error than evenly spaced 4-bit at no extra memory. It is the 4-bit type QLoRA uses for its frozen base. The next lesson covers double quantization compressing the quantization scale values themselves.

