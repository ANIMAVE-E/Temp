# GPTQ

*AI Engineer › Fine-Tuning › Quantization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/gptq

The previous lesson covered int4 quantization and showed that plain rounding with group scales still loses some accuracy. This lesson covers GPTQ a post-training method that uses a small calibration set to decide how to round each weight. It quantizes one column of a layer at a time and adjusts the remaining columns to cancel the error so the layer's output stays close to the original.

![A full precision model with GPTQ quantizing layer by layer using sample data producing an accurate int4 model](../images/gptq/1785868825609-767779045.png)

*This is exactly what GPTQ does: it quantizes a model layer by layer using sample data to carefully preserve accuracy even at aggressive int4 precision.*

---

## 1. Introduction

### 1.1 What is it?

GPTQ (from the 2022 paper GPTQ: Accurate Post-Training Quantization for Generative Pre-trained Transformers by Frantar Ashkboos Hoefler and Alistarh) is a one shot weight quantization method. For every linear layer it collects the inputs that the layer sees on calibration data. It then quantizes the weight matrix one input column at a time. After each column it updates the columns not yet quantized so that W x X stays as close as possible to the original. It needs no retraining and no gradients.

### 1.2 Why does it exist?

Round to nearest treats every weight on its own and only tries to keep each weight close to its original value. What actually matters is the layer's output. Some input channels carry large or correlated activations so an error in their weights matters a lot while others barely matter. GPTQ uses the statistics of real inputs to push rounding errors into directions the layer's output does not care about. This keeps 4 bit and even 3 bit models close to the original quality.

### 1.3 Why should you learn it?

GPTQ was the first method to quantize 175B parameter models to 3 to 4 bits with little loss. It took about four GPU hours on a single A100. GPTQ int4 checkpoints are published for most popular open models and are served by vLLM SGLang and TensorRT-LLM. Knowing how it works helps you choose calibration data group size and act order settings and understand why a GPTQ model sometimes behaves worse than expected.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A family splits a fixed monthly budget across categories and has to round each one to the nearest ₹500. If rent is rounded up by ₹300 they cut ₹300 from the next categories that can absorb it such as eating out rather than from medicines. GPTQ does the same. After rounding one weight it shifts the error to the remaining weights where it hurts the output least.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team quantized a 14B model to int4 with plain rounding and saw its answers on Hindi and English support tickets get noticeably worse. Re-quantizing with GPTQ using 512 real support conversations as calibration data gave the same 4 bit size with quality much closer to the bf16 model on their test set.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The int4 quantization lesson showed that 16 levels are coarse even with group scales. GPTQ is one of the main calibrated answers to that problem. AWQ in the next lesson is the other. It protects important weight channels by scaling instead of correcting errors.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| GPTQ | A post-training method that quantizes weights column by column and updates the rest of the layer to cancel the error |
| Calibration data | A few hundred sample texts run through the model to record each layer's inputs |
| Layer reconstruction objective | Choose quantized weights Q so that \|\|W X − Q X\|\| is as small as possible on calibration inputs X |
| Hessian H | H = 2 X Xᵀ. It describes how much each pair of input channels affects the output error |
| Error compensation | After quantizing a column the remaining unquantized columns are updated using the inverse Hessian |
| Dampening | A small value added to the diagonal of H so it can be inverted safely. damp_percent in most tools |
| Act order (desc_act) | Quantize columns in order of decreasing Hessian diagonal so the most important ones go first. Often better quality but can be slower to run |
| Group size | Weights per scale as in the int4 lesson. 128 is the usual default |

### 3.2 Fundamental principles

Round to nearest minimises error in each weight. GPTQ minimises error in the layer output. It builds on an older idea called Optimal Brain Quantization. The key formula is simple once H is known. After column i is rounded with error e the other columns j > i are changed by −e x Hinv[i, j] / Hinv[i, i]. GPTQ made this fast enough for huge models by fixing the column order for all rows and using a Cholesky form of the inverse Hessian. It also processes columns in blocks so the work fits GPU memory.

![Naive int4 rounding weights without considering impact compared with GPTQ adjusting remaining weights to compensate for error](../images/gptq/1785868827466-842310580.png)

*This comparison is exactly why GPTQ preserves accuracy so much better than simply rounding every weight independently.*

### 3.3 Important components

- Calibration pass: run calibration text through the model and capture inputs to each linear layer.
- Hessian per layer: H = 2 X Xᵀ plus dampening. Its size is input dim x input dim.
- Column loop: quantize one column with the group scale then spread its error to the remaining columns.
- Sequential blocks: quantize transformer blocks one after another feeding each block the outputs of the already quantized blocks before it.
- Packing: store the int4 values with scales and zero points in the GPTQ checkpoint format.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Run 128 to 1024 calibration samples through the model and record the inputs X of every linear layer in the first block.
> - Build H = 2 X Xᵀ add dampening and compute the Cholesky form of its inverse.
> - For each column in order: round it to int4 with its group scale then subtract its scaled error from the columns not yet quantized.
> - Repeat for every linear layer in the block then pass the calibration data through the quantized block to get inputs for the next block.
> - Pack the int4 weights with scales and zero points and save the checkpoint.

### 4.2 Internal processing

Each column update is a cheap rank one change to the remaining weight matrix so the whole layer costs about the same as a few matrix multiplies. Quantizing 7B to 13B models takes minutes to an hour on one GPU. The calibration inputs never leave the process and only the quantized weights scales and zero points are saved. At inference time a GPTQ model is just an int4 model and runs with the same kernels as any other int4 checkpoint.

![Calibration data fed through the model one layer quantized at a time remaining weights adjusted to offset error process repeated](../images/gptq/1785868829012-686872213.png)

*This flow is exactly how GPTQ systematically preserves accuracy while quantizing an entire model down to int4 precision.*

### 4.3 Data flow

Data flows forward through the model once per block: calibration text goes in and the recorded layer inputs build H. Quantized weights come out. Because each block sees inputs from already quantized blocks the later layers also correct for errors made earlier.

![GPTQ preserving accuracy by correcting for errors as introduced and using real sample data to guide calibration](../images/gptq/1785868830601-465420492.png)

*This is exactly why GPTQ became one of the most widely adopted methods for producing high-quality quantized language models.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A trained large language model has GPTQ's calibration process applied layer by layer producing an accurate int4 quantized model deployed with a much smaller memory footprint.

![A trained large language model with GPTQ calibration applied layer by layer accurate int4 model produced deployed with smaller memory footprint](../images/gptq/1785868832499-358429970.png)

*This end-to-end view is exactly how GPTQ turns a full precision model into a compact accurate int4 version ready for deployment.*

### 5.2 Component interaction

- The next lesson covers AWQ which protects the most important weight channels with scaling instead of error compensation.
- Int4 quantization from the previous lesson is the format GPTQ usually targets with group size 128.
- GGUF later in this module is llama.cpp's own file format with its own quantization types. GPTQ checkpoints are a different format and are not stored as GGUF.
- Post-training quantization at the end of this module puts GPTQ next to other calibration based methods.

### 5.3 Scalability considerations

GPTQ quantization time grows with model size and with input dimension since H is input dim x input dim per layer. A 70B model needs a GPU large enough to hold one block in 16 bit plus the Hessians and usually takes a few hours. Serving cost is the same as any int4 model.

### 5.4 Where it fits in production

Many model publishers release GPTQ-Int4 checkpoints next to the bf16 weights. Teams also run GPTQ themselves on their fine-tuned models with in domain calibration data and serve the result with vLLM.

---

## 6. Examples

### 6.1 Beginner example

Quantize a small model with GPTQ through Transformers using your own prompts as calibration data. It needs a CUDA GPU and the gptqmodel package. calibration_prompts.txt holds one real user prompt per line.

```python
from transformers import AutoModelForCausalLM, AutoTokenizer, GPTQConfig

MODEL = "Qwen/Qwen2.5-1.5B-Instruct"
OUTPUT = "qwen2.5-1.5b-instruct-gptq-int4"

tokenizer = AutoTokenizer.from_pretrained(MODEL)
prompts = open("calibration_prompts.txt", encoding="utf-8").read().splitlines()
calibration = [
    tokenizer.apply_chat_template([{"role": "user", "content": p}], tokenize=False)
    for p in prompts
]

config = GPTQConfig(
    bits=4,
    group_size=128,
    dataset=calibration,
    tokenizer=tokenizer,
    desc_act=False,
)
model = AutoModelForCausalLM.from_pretrained(MODEL, quantization_config=config, device_map="auto")
model.save_pretrained(OUTPUT)
tokenizer.save_pretrained(OUTPUT)
```

Wrapping prompts in the chat template matters. A chat model sees template tokens in real use so its layer inputs during calibration should include them too. Load the saved folder with AutoModelForCausalLM.from_pretrained or serve it with vLLM.

### 6.2 Intermediate example

Quantize the same model twice with GPTQ: once with generic web text and once with 512 prompts from your own domain. Compare both with the bf16 model on your evaluation set. Domain calibration data often helps most on narrow tasks.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> In the GPTQ paper the authors quantized OPT-175B and BLOOM-176B to 3 and 4 bits in about four GPU hours each on a single A100. At 4 bits the perplexity was close to the fp16 model while round to nearest at 3 bits broke down badly. This result is why GPTQ quickly became the standard way to publish int4 open models.

---

## 7. Code Implementation

### 7.1 Complete implementation

This runnable numpy script implements the core GPTQ loop for one layer with 4 bit groups of 128. It compares it with round to nearest on held out inputs. The inputs are made correlated and a few channels are much larger which is typical of real LLM activations.

```python
import numpy as np

rng = np.random.default_rng(0)
D_OUT, D_IN, GROUP = 256, 512, 128


def make_inputs(n):
    mixing = rng.normal(0, 1, size=(D_IN, D_IN)) / np.sqrt(D_IN)
    channel_scale = np.ones(D_IN)
    channel_scale[:8] = 10.0
    def sample(count):
        base = rng.normal(0, 1, size=(D_IN, count))
        return (mixing @ base + 0.3 * base) * channel_scale[:, None]
    return sample(n), sample(n)


def group_params(w_group):
    w_min = w_group.min(axis=1, keepdims=True)
    w_max = w_group.max(axis=1, keepdims=True)
    scale = (w_max - w_min) / 15
    zero = np.round(-w_min / scale)
    return scale, zero


def quantize(w_col, scale, zero):
    q = np.clip(np.round(w_col / scale) + zero, 0, 15)
    return (q - zero) * scale


def rtn(W):
    Q = np.empty_like(W)
    for g in range(0, D_IN, GROUP):
        scale, zero = group_params(W[:, g:g + GROUP])
        Q[:, g:g + GROUP] = quantize(W[:, g:g + GROUP], scale, zero)
    return Q


def gptq(W, X, damp=0.01):
    W = W.copy()
    Q = np.zeros_like(W)
    H = 2 * X @ X.T
    H += damp * np.mean(np.diag(H)) * np.eye(D_IN)
    Hinv = np.linalg.cholesky(np.linalg.inv(H)).T
    for i in range(D_IN):
        if i % GROUP == 0:
            scale, zero = group_params(W[:, i:i + GROUP])
        q = quantize(W[:, i:i + 1], scale, zero)
        Q[:, i:i + 1] = q
        err = (W[:, i:i + 1] - q) / Hinv[i, i]
        W[:, i + 1:] -= err @ Hinv[i:i + 1, i + 1:]
    return Q


def output_error(W, Q, X):
    return np.linalg.norm((W - Q) @ X) / np.linalg.norm(W @ X)


if __name__ == "__main__":
    W = rng.normal(0, 0.02, size=(D_OUT, D_IN))
    X_calib, X_test = make_inputs(1024)

    Q_rtn = rtn(W)
    Q_gptq = gptq(W, X_calib)

    print(f"Weight error  RTN:  {np.abs(W - Q_rtn).mean():.6f}")
    print(f"Weight error  GPTQ: {np.abs(W - Q_gptq).mean():.6f}")
    print(f"Output error  RTN:  {output_error(W, Q_rtn, X_test):.4%}")
    print(f"Output error  GPTQ: {output_error(W, Q_gptq, X_test):.4%}")
```

Output:

```text
Weight error  RTN:  0.001738
Weight error  GPTQ: 0.003659
Output error  RTN:  9.7779%
Output error  GPTQ: 5.8784%
```

### 7.2 Code explanation

- make_inputs builds calibration and test inputs with correlated channels and 8 large channels.
- rtn rounds each group of weights to its nearest 4 bit level independently.
- gptq builds H = 2 X Xᵀ adds 1 percent dampening and takes the upper Cholesky factor of H inverse. For each column it rounds then pushes the scaled error into the columns to its right.
- Group scales are computed when the loop reaches the start of each group from the already updated weights as the reference implementation does.
- GPTQ ends with larger weight error than RTN but a much smaller output error on unseen inputs (about 5.9 percent versus 9.8 percent). It changes weights on purpose to protect the output.

### 7.3 Best coding practices

- Use GPTQModel llm-compressor or the Transformers GPTQConfig integration rather than your own code for real models.
- Use 128 to 1024 calibration samples that look like real traffic and use the chat template for chat models.
- Start with group size 128 and symmetric quantization then try desc_act if quality is short and your serving kernel supports it well.
- Evaluate on your own task and compare with RTN and bf16.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- GPTQModel: the actively maintained GPTQ library that replaced the archived AutoGPTQ and is the backend of the Transformers GPTQ integration.
- llm-compressor: applies GPTQ through its GPTQModifier and saves checkpoints for vLLM.
- Hugging Face Transformers: GPTQConfig to quantize on load and to load GPTQ checkpoints.
- vLLM SGLang and TensorRT-LLM: serve GPTQ int4 models with fast kernels such as Marlin.

### 8.2 Frameworks

Use vLLM or SGLang to serve GPTQ checkpoints in production. Transformers is fine for testing and small scale use. Check that the engine picks a fast kernel such as Marlin for your GPU.

### 8.3 Tools

lm-evaluation-harness and your own prompt set compare quality. Perplexity on a held out text set is a quick sanity check after quantizing.

### 8.4 When to use each

Use GPTQ when you want int4 weights with better quality than plain rounding and have a GPU for the quantization step. Compare it with AWQ from the next lesson on your own data. Both are widely supported and either can win depending on the model.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Much better int4 and int3 quality than round to nearest at the same size.
- No retraining. A 7B model quantizes in minutes on one GPU.
- Wide support in model hubs tools and serving engines.

### 9.2 Drawbacks

- Needs calibration data and a GPU for the quantization step.
- Can overfit to the calibration set so quality may drop on inputs that look very different.
- Act order can slow inference with some kernels.
- Like all weight-only int4 methods its speedup shrinks at large batch sizes.

### 9.3 Trade-offs

GPTQ spends a little one time compute and some calibration data to get noticeably better int4 quality. The main risk is a calibration set that does not match real use.

### 9.4 Common mistakes

- Calibrating a chat model on plain web text without the chat template.
- Using too few samples (under about 64) so H is poorly estimated.
- Skipping evaluation on the real task and trusting perplexity alone.
- Quantizing the embedding or output layer to int4 when the tool lets you keep them in 16 bit.

---

## 10. Best Practices

### 10.1 Industry standards

The common default is 4 bits group size 128 symmetric with 128 to 512 calibration samples of in domain text.

### 10.2 Optimization techniques

Match calibration data to deployment traffic in language format and length. Mix in some general text if the model must also stay good at general tasks.

### 10.3 Performance recommendations

Compare GPTQ with RTN and AWQ on the same evaluation and pick the best. Benchmark speed in your serving engine since kernel choice matters as much as the method.

---

## 11. Real Company Usage

### 11.1 IST Austria and ETH Zurich

GPTQ was developed by researchers at IST Austria and ETH Zurich and published at ICLR 2023. The same group later released the Marlin int4 kernel used by vLLM.

### 11.2 Hugging Face

Hugging Face integrated GPTQ into Transformers in 2023 so GPTQ checkpoints load with from_pretrained and models can be quantized with GPTQConfig.

### 11.3 Alibaba Qwen

The Qwen team publishes official GPTQ-Int4 and GPTQ-Int8 versions of many Qwen models on Hugging Face.

### 11.4 vLLM

vLLM serves GPTQ checkpoints with Marlin and other int4 kernels which makes GPTQ models practical for high throughput serving.

### 11.5 Red Hat

Red Hat's llm-compressor (from the former Neural Magic team) offers GPTQ as a standard step for producing compressed checkpoints for vLLM.

### 11.6 ModelCloud

ModelCloud maintains GPTQModel the library that Transformers now uses as its GPTQ backend.

### 11.7 Production architecture

A typical pipeline fine-tunes in bf16 collects a few hundred real prompts as calibration data runs GPTQ at 4 bits evaluates against bf16 and AWQ and serves the winner with vLLM.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Extend the section 7 script into a small GPTQ lab to see which settings matter.

### 12.2 Step-by-step implementation

1. Run the script and then change GROUP to 32 and 512 and record RTN and GPTQ output errors.
2. Change the dampening from 0.01 to 0.1 and 0.001 and see when results get worse or unstable.
3. Add act order: sort columns by the diagonal of H from largest to smallest before the loop and undo the order at the end.
4. Calibrate on inputs without the 8 large channels and test on inputs with them to see the effect of mismatched calibration data.
5. If you have a GPU run the GPTQConfig example on a 0.5B to 1.5B model and compare answers with bf16.

### 12.3 Production-ready approach

For production keep the calibration set under version control quantize with a maintained library and keep an evaluation report next to every GPTQ checkpoint.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common problems are a GPTQ model that is fine on benchmarks but worse on real chats because calibration skipped the chat template. Others are a Cholesky error from an ill conditioned H that needs more dampening or more samples and slower than expected inference when act order is on with a kernel that handles it poorly.

### 13.2 Debugging techniques

Measure perplexity on held out text and compare greedy outputs with bf16 on fixed prompts. If one layer shows a large error increase dampening or calibration samples or keep that layer in higher precision.

### 13.3 Monitoring

Track task quality against the bf16 model and latency and throughput per replica. Watch for drift if real prompts change a lot from the calibration set.

### 13.4 Logging

Log the GPTQ settings (bits group size sym desc_act damp) the calibration set version and the library version with every checkpoint.

### 13.5 Security

Calibration data can contain user text so remove personal data before using it. Only the weights are saved but the calibration files themselves should be stored securely.

### 13.6 Cost optimization

GPTQ costs minutes to hours of one GPU once and can let a model run in int4 at near bf16 quality which can halve or quarter serving GPUs.

---

## 14. Summary

### 14.1 Key takeaways

- GPTQ quantizes weights column by column and updates the remaining columns to cancel output error.
- It uses H = 2 X Xᵀ from calibration inputs and needs no retraining.
- It gives better int4 and int3 quality than round to nearest at the same size.

### 14.2 Important points to remember

- Use representative calibration data with the chat template for chat models.
- Use maintained tools such as GPTQModel or llm-compressor and evaluate on your own task.
- The next lesson covers AWQ a technique that protects the most important weights.

### 14.3 Quick revision

GPTQ uses calibration inputs to quantize each layer column by column and spreads each rounding error into the remaining weights where it hurts the output least. It gives int4 models much closer to bf16 quality than plain rounding. The next lesson covers AWQ a technique that protects the most important weights.

