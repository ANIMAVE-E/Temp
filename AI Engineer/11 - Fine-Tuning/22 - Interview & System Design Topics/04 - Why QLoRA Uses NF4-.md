# Why QLoRA Uses NF4

*AI Engineer › Fine-Tuning › Interview & System Design Topics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/why-qlora-uses-nf4

The previous lesson compared SFT and RLHF as two stages of training. This lesson answers a sharper technical question that interviewers love: why does QLoRA store weights in NF4 instead of plain 4-bit integers or 4-bit floats? The answer comes from how trained weights are distributed and you can prove it with a few lines of NumPy.

![Neural network weights clustering near zero with NF4 placing quantization levels to match that pattern QLoRA achieving higher accuracy than plain 4-bit](../images/why-qlora-uses-nf4/1785875788804-862631214.png)

*This is exactly the answer this lesson explains: NF4 places its quantization levels to match how neural network weights actually cluster letting QLoRA achieve higher accuracy than plain 4-bit quantization would.*

---

## 1. Introduction

### 1.1 What is it?

NF4 (4-bit NormalFloat) is the data type QLoRA uses to store the frozen base model. A 4-bit code can hold only 16 values. NF4 picks those 16 values as quantiles of a standard normal distribution and scales them to the range minus 1 to 1. Each block of 64 weights is divided by its largest absolute value and then every weight is replaced by the nearest of the 16 NF4 values. Only the 4-bit index and one scale per block are stored.

### 1.2 Why does it exist?

Trained weights in a transformer are roughly normally distributed around zero. Most values are small and very few are large. A uniform 4-bit grid spends as many levels on the rare large values as on the crowded area near zero so most weights get coarse rounding. NF4 places levels so that each one is used about equally often for normal data. The QLoRA paper (Dettmers and others 2023) found NF4 gave clearly better results than 4-bit floats (FP4) and 4-bit integers. With double quantization it matched 16-bit fine-tuning on their benchmarks.

### 1.3 Why should you learn it?

Saying NF4 is better is easy. Explaining why it fits normally distributed weights and what blockwise scaling and the exact zero do and what it costs at runtime shows real understanding. It also helps you avoid a real bug: Hugging Face BitsAndBytesConfig defaults to fp4 so you must ask for nf4 explicitly.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A tailor in Surat stocks ready-made shirts in only 16 sizes. Most customers are close to average build so a smart tailor keeps many sizes close together around the middle and only a few far apart for very small and very large customers. Spreading 16 sizes evenly from smallest to largest would leave most customers in a poorly fitting size. NF4 is the smart tailor's size chart for weights.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team fine-tuning a 33B model with QLoRA sees noticeably worse results than a colleague's run on the same data. The difference turns out to be one config line: their run used the default fp4 type instead of nf4. They need to understand why the data type matters so they can review configs with confidence.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The NF4 Quantization and Double Quantization lessons in the LoRA and QLoRA module explained how the format works. This lesson focuses on the reasoning behind the design. That reasoning is what an interviewer is testing when they ask why QLoRA uses NF4.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| NF4 | 4-bit NormalFloat: 16 levels placed at quantiles of a normal distribution and scaled to minus 1 to 1 |
| Quantile quantization | Choosing levels so each one covers an equal share of the data |
| Blockwise absmax scaling | Dividing each block of 64 weights by its largest absolute value so it fits minus 1 to 1 |
| Quantization error | The difference between the original weight and the value restored from its 4-bit code |
| FP4 | A 4-bit floating point format with sign and exponent and mantissa bits and the bitsandbytes default |
| Double quantization | Quantizing the per-block scales to 8-bit to save about 0.37 bits per parameter |
| Compute dtype | The 16-bit type weights are dequantized to before each matrix multiply |

### 3.2 Fundamental principles

For a fixed number of levels the error is lowest when levels are dense where data is dense. Weights after blockwise scaling still look roughly normal: many near zero and few near plus or minus 1. Placing levels at equal probability quantiles of that shape means each code is used about equally often. That gives the most information per 4 bits. Because every block is first divided by its own absmax the same 16 levels work for any layer whatever its standard deviation.

| Property | INT4 uniform | FP4 | NF4 |
|---|---|---|---|
| Level spacing | Even across the range | Dense near zero by exponent design | Dense near zero by normal quantiles |
| Matched to normal weights | No | Partly | Yes by construction |
| Exact zero | Yes with symmetric levels | Yes | Yes |
| Error on normal weights | Highest | Middle | Lowest of the three in the QLoRA paper |
| Hardware support | Common in inference kernels | Native FP4 types on newest GPUs differ from bitsandbytes FP4 | Lookup table and dequantized in software |

![Plain 4-bit using evenly spaced levels across the full range compared with NF4 concentrating levels where weights actually cluster](../images/why-qlora-uses-nf4/1785875791117-975232702.png)

*This comparison is exactly the specific technical reasoning behind why NF4 not plain uniform 4-bit was chosen for QLoRA.*

### 3.3 Important components

- The 16 NF4 values: fixed numbers built from normal quantiles. There are 7 negative and 8 positive values plus an exact zero.
- Block size of 64: small blocks keep one outlier from ruining the scale for many weights.
- One absmax scale per block: stored in fp32 or as 8-bit with double quantization.
- Compute dtype: NF4 is only a storage format. Every matmul runs in bf16 after dequantization.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Take quantiles of the standard normal distribution so that each bin holds equal probability.
> - Build 8 positive and 7 negative values plus exact zero to get 16 levels and scale them to minus 1 to 1.
> - Split each weight matrix into blocks of 64 values.
> - Divide each block by its absmax so its values lie in minus 1 to 1.
> - Store the index of the nearest NF4 level for every weight and the block's scale.
> - At compute time look up the level and multiply by the scale to get a bf16 weight.

### 4.2 Internal processing

Sixteen values cannot be placed symmetrically around zero and still include zero itself because 16 is even. NF4 solves this by giving one side one extra level. Exact zero matters because zero-valued weights and padding must stay exactly zero after restoring. The extreme values come from a normal quantile at about 0.968 rather than 1.0 because the quantile at 1.0 would be infinite. Dequantization is a table lookup followed by one multiply. That is cheap but it runs before every matmul and in both the forward and backward pass. That is why QLoRA steps are slower than LoRA.

![Neural network weights following a roughly normal distribution NF4's 16 levels designed to match more levels near zero quantization error minimized](../images/why-qlora-uses-nf4/1785875792969-845753788.png)

*This flow is exactly the design reasoning that led to NF4's specific bucket placement rather than a generic evenly spaced format.*

### 4.3 Data flow

A common interview framing asks why not just use plain uniform 4-bit and what problem NF4 actually solves. Data flows from bf16 weights through blockwise scaling to 4-bit codes on disk and in GPU memory. On every use the codes are turned back into bf16 values. A short answer you can give:

> 💡 **Sample interview answer**
> 
> Pretrained weights are roughly normal around zero. A uniform 4-bit grid wastes levels on rare large values and rounds the many small values coarsely. NF4 places its 16 levels at normal quantiles so each level is used about equally often. That minimises error and maximises information per code for this kind of data. Blockwise absmax scaling makes one table work for every layer. An exact zero keeps zeros exact. QLoRA showed NF4 beats FP4 and INT4 and with double quantization matches 16-bit fine-tuning.

![Common interview framing asking why not just use plain uniform 4-bit and what specific problem NF4 actually solves](../images/why-qlora-uses-nf4/1785875794963-859910964.png)

*This is exactly the kind of question this lesson prepares a clear confident technically grounded answer for.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

When a base model is loaded for QLoRA every linear layer is replaced by a 4-bit layer that holds NF4 codes and block scales. Embeddings and the output head usually stay in 16-bit. LoRA adapters sit next to the 4-bit layers in bf16. During training the 4-bit weights never change. Only the adapters learn and they learn to correct whatever small errors the NF4 rounding introduced.

![A base model quantized for QLoRA with NF4 chosen for weight distribution match accurate 4-bit representation QLoRA proceeding with minimal accuracy loss](../images/why-qlora-uses-nf4/1785875796724-895897732.png)

*This end-to-end view is exactly how the specific reasoning behind NF4's design translates into real practical accuracy benefits for QLoRA.*

### 5.2 Component interaction

- This builds on 4-bit Quantization and NF4 Quantization and Double Quantization from the LoRA and QLoRA module.
- INT4 Quantization in the Quantization module shows the uniform integer format NF4 is compared with here.
- LoRA vs QLoRA two lessons earlier explains the memory side of the same decision.
- The next lesson estimates how much GPU memory a project needs using these bytes per parameter numbers.

### 5.3 Scalability considerations

The cost of NF4 is a fixed 4 bits per weight plus scale overhead. With fp32 scales on blocks of 64 that overhead is 0.5 bits per weight. Double quantization stores the scales in 8-bit with their own second level scales and brings it down to about 0.127 bits. For a 65B model that saving is about 3 GB. Accuracy matters more as models grow because a 70B model has ten times more weights to round than a 7B model.

### 5.4 Where it fits in production

NF4 is the standard choice for QLoRA training. For high throughput serving teams more often use formats with fast dedicated kernels such as AWQ or GPTQ or hardware FP8. On the newest GPUs native 4-bit floats such as MXFP4 and NVFP4 also exist. OpenAI's gpt-oss models for example ship their expert weights in MXFP4. NF4 remains the reference answer for why QLoRA trains well at 4 bits.

---

## 6. Examples

### 6.1 Beginner example

Take a block of weights drawn from a normal distribution with standard deviation 0.02 which is typical of transformer layers. Quantize it with 15 evenly spaced integer levels and again with the 16 NF4 levels. NF4 gives lower error because more of its levels sit where most weights are. Section 7 runs exactly this test.

### 6.2 Intermediate example

Count how often each 4-bit code is used. With the uniform grid the codes near zero are crowded and the outer codes are almost empty so the codes carry only about 3.5 bits of real information. With NF4 usage is much more even at about 3.9 bits. This is the information argument behind the design.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A platform team adds a config check to every QLoRA job. It fails the job if bnb_4bit_quant_type is not nf4 or if double quantization is off or if the compute dtype is fp32. This catches the silent fp4 default before anyone wastes GPU hours on a weaker run.

---

## 7. Code Implementation

### 7.1 Complete implementation

This script builds the NF4 table the same way the QLoRA paper does. It then quantizes normally distributed weights in blocks of 64 with both NF4 and a symmetric uniform INT4 grid. It reports the mean squared error and how much information each code really carries.

```python
import numpy as np
from scipy.stats import norm


def nf4_levels(offset=0.9677083):
    positive = norm.ppf(np.linspace(offset, 0.5, 9)[:-1])
    negative = -norm.ppf(np.linspace(offset, 0.5, 8)[:-1])
    levels = np.sort(np.concatenate([positive, [0.0], negative]))
    return levels / np.abs(levels).max()


def int4_levels():
    return np.arange(-7, 8) / 7


def quantize_blockwise(weights, levels, block_size=64):
    blocks = weights.reshape(-1, block_size)
    absmax = np.abs(blocks).max(axis=1, keepdims=True)
    normalized = blocks / absmax
    codes = np.abs(normalized[..., None] - levels).argmin(axis=-1)
    restored = levels[codes] * absmax
    return restored.reshape(weights.shape), codes


def code_entropy_bits(codes, n_levels):
    counts = np.bincount(codes.ravel(), minlength=n_levels)
    p = counts[counts > 0] / counts.sum()
    return float(-(p * np.log2(p)).sum())


rng = np.random.default_rng(0)
weights = rng.normal(0.0, 0.02, size=64 * 4096)

print("NF4 levels:", np.round(nf4_levels(), 4).tolist())
for name, levels in [("INT4 uniform", int4_levels()), ("NF4", nf4_levels())]:
    restored, codes = quantize_blockwise(weights, levels)
    mse = np.mean((weights - restored) ** 2)
    print(f"{name:12s} mean squared error {mse:.3e}  bits of information per code {code_entropy_bits(codes, len(levels)):.2f}")
```

Running it prints:

```text
NF4 levels: [-1.0, -0.6962, -0.5251, -0.3949, -0.2844, -0.1848, -0.091, 0.0, 0.0796, 0.1609, 0.2461, 0.3379, 0.4407, 0.5626, 0.723, 1.0]
INT4 uniform mean squared error 4.674e-06  bits of information per code 3.50
NF4          mean squared error 3.386e-06  bits of information per code 3.88
```

The printed levels match the table bitsandbytes uses. In Transformers you get this format with one config line:

```python
import torch
from transformers import BitsAndBytesConfig

bnb_config = BitsAndBytesConfig(
    load_in_4bit=True,
    bnb_4bit_quant_type="nf4",
    bnb_4bit_use_double_quant=True,
    bnb_4bit_compute_dtype=torch.bfloat16,
)
print(bnb_config.bnb_4bit_quant_type, bnb_config.bnb_4bit_use_double_quant)
```

This prints nf4 True. Leaving out bnb_4bit_quant_type would give fp4.

### 7.2 Code explanation

- nf4_levels takes 8 positive and 7 negative normal quantiles plus zero and divides by the largest so the table spans minus 1 to 1.
- int4_levels is the symmetric uniform grid from minus 7 to 7 divided by 7 with zero included.
- quantize_blockwise divides each block of 64 by its absmax and picks the nearest level and multiplies back.
- code_entropy_bits measures how evenly the codes are used. 4.0 would mean every code is used equally.
- NF4 cuts the mean squared error by about 28 percent here and raises the information per code from 3.50 to 3.88 bits.

### 7.3 Best coding practices

- Use the bitsandbytes NF4 layers through Transformers for real training. This script is for understanding only.
- Always set bnb_4bit_quant_type to nf4 explicitly.
- Turn on double quantization for large models since it costs almost nothing in quality.
- Use bf16 as the compute dtype so dequantized weights keep enough range.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- bitsandbytes: the original NF4 and FP4 implementation with 4-bit linear layers and paged optimizers.
- Transformers: exposes NF4 through BitsAndBytesConfig and quantization_config.
- PEFT: adds LoRA adapters on top of the 4-bit layers and provides prepare_model_for_kbit_training.

### 8.2 Frameworks

Unsloth and Axolotl and LLaMA-Factory and TRL all use bitsandbytes NF4 for their QLoRA modes. Their example configs set nf4 and double quantization explicitly.

### 8.3 Tools

Plot a histogram of one layer's weights with NumPy and Matplotlib to see the bell shape yourself. Then run the script in section 7 on those real weights instead of random ones.

### 8.4 When to use each

Use NF4 for QLoRA training and for quick 4-bit loading of a model for experiments. Use AWQ or GPTQ or FP8 or native FP4 formats when you need the fastest serving kernels on your hardware.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Lower rounding error than uniform INT4 and FP4 on normally distributed weights at the same 4 bits.
- One fixed table works for every layer thanks to blockwise absmax scaling.
- Exact zero is preserved.
- No calibration data is needed. Quantization happens at load time.

### 9.2 Drawbacks

- Dequantization runs before every matmul so training and inference are slower than in bf16.
- Weights that are far from normal or have big outliers within a block get less benefit.
- NF4 has no native tensor core support so it relies on software dequantization kernels.
- Calibration based methods such as GPTQ and AWQ can preserve accuracy better for pure inference.

### 9.3 Trade-offs

NF4 trades a little compute for much less memory and the best accuracy among simple 4-bit formats that need no calibration. That is exactly the trade QLoRA wants for a frozen base that only needs to be good enough for adapters to learn on top of.

### 9.4 Common mistakes

- Explaining NF4 as a better 4-bit format without mentioning the normal distribution of weights.
- Forgetting that BitsAndBytesConfig defaults to fp4.
- Thinking NF4 does the arithmetic in 4 bits. It only stores in 4 bits and computes in bf16.
- Assuming NF4 suits activations or arbitrary data. It is designed for zero-centred bell-shaped weights.

---

## 10. Best Practices

### 10.1 Industry standards

The standard QLoRA config is NF4 with double quantization and bf16 compute and blocks of 64. Most open recipes use exactly these settings.

### 10.2 Optimization techniques

If QLoRA is too slow try kernels built for it such as those in Unsloth before giving up on 4-bit. If memory allows switch to LoRA on a bf16 base and avoid dequantization entirely.

### 10.3 Performance recommendations

For a new model family compare a short QLoRA run against a short LoRA run on the same data. The gap shows how much NF4 rounding costs for that model. It is usually small but worth measuring once.

---

## 11. Real Company Usage

### 11.1 Google

Google's Gemma documentation includes a QLoRA fine-tuning tutorial that loads the model in 4-bit NF4 with bitsandbytes.

### 11.2 OpenAI

OpenAI's gpt-oss models use a different 4-bit float format (MXFP4) for their expert weights. That is a good contrast: hardware friendly floats for serving and NF4 for QLoRA training.

### 11.3 Meta

Meta's Llama cookbook can load the base model in 4-bit through bitsandbytes for memory efficient PEFT fine-tuning.

### 11.4 Hugging Face

Hugging Face added NF4 and double quantization to Transformers together with the QLoRA authors in 2023. Its documentation recommends nf4 for training 4-bit models.

### 11.5 Amazon

AWS and Hugging Face examples for fine-tuning open models on SageMaker with QLoRA use the same nf4 BitsAndBytesConfig.

### 11.6 Microsoft

Microsoft's Phi cookbook QLoRA guides load Phi models with 4-bit NF4 quantization before adding LoRA adapters.

### 11.7 Production architecture

A typical production QLoRA job loads the base in NF4 with double quantization and trains bf16 adapters. It then merges them into a bf16 copy of the base or serves them as adapters. The data type is recorded with the run so later comparisons stay fair.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small notebook that measures NF4 and INT4 error on real weights from a small open model instead of random numbers.

### 12.2 Step-by-step implementation

1. Load a small model such as a 100M to 500M parameter model with Transformers on CPU.
2. Take one attention and one MLP weight matrix and flatten them.
3. Plot their histograms and check how close they are to a normal shape.
4. Run quantize_blockwise from section 7 with both tables and compare error and bits per code.
5. Try block sizes of 32 and 64 and 256 and note how error changes.

### 12.3 Production-ready approach

In real projects you never write the quantizer yourself. Use BitsAndBytesConfig with nf4 and double quantization. Add a config check that rejects fp4 for QLoRA jobs. Measure a short LoRA versus QLoRA comparison for each new model family.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common bug is leaving bnb_4bit_quant_type at its fp4 default. Another is setting the compute dtype to fp16 on a model trained in bf16 which can overflow. A third is expecting 4-bit memory savings for layers that bitsandbytes does not quantize such as embeddings and the output head.

### 13.2 Debugging techniques

When a 4-bit model underperforms print the model's quantization config and confirm nf4 and the compute dtype. Then compare a few layer outputs against the bf16 model on the same input to see where the error grows.

### 13.3 Monitoring

Track evaluation loss of the 4-bit base before training starts. It should be close to the bf16 base. A big gap points to a config problem rather than a training problem.

### 13.4 Logging

Log quant type and double quantization and compute dtype and block size for every QLoRA run.

### 13.5 Security

Quantized checkpoints shared on model hubs can be modified like any other weights. Download them only from trusted publishers and prefer safetensors files.

### 13.6 Cost optimization

NF4 costs the same memory as any 4-bit format and gives better accuracy so there is no reason to pick FP4 for QLoRA. Double quantization saves a few more gigabytes on large models for free.

---

## 14. Summary

### 14.1 Key takeaways

- Pretrained weights are roughly normal around zero.
- NF4 places its 16 levels at normal quantiles so each level is used about equally often and rounding error is low.
- Blockwise absmax scaling lets one fixed table serve every layer and the exact zero keeps zeros exact.
- NF4 is a storage format. Computation happens in bf16 after dequantization.

### 14.2 Important points to remember

- Set bnb_4bit_quant_type to nf4 because the default is fp4.
- Combine NF4 with double quantization and bf16 compute for QLoRA.
- For pure serving other 4-bit formats with faster kernels may suit better.
- The next lesson estimates how much GPU memory a fine-tuning project needs.

### 14.3 Quick revision

QLoRA uses NF4 because its 16 levels follow the normal distribution of trained weights. That gives lower error and more information per code than uniform INT4 or FP4 at the same 4 bits. Weights are scaled per block of 64 and dequantized to bf16 for every matmul. The next lesson covers how much GPU is needed.

