# Int8 Quantization

*AI Engineer › Fine-Tuning › Quantization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/int8-quantization

The previous lesson covered what quantization is: mapping numbers to a small set of integer levels with a scale. This lesson covers int8 quantization the most widely supported low precision format. It looks at how int8 is applied to weights and activations why LLMs have a special outlier problem at 8 bits and how tools such as LLM.int8() and SmoothQuant solve it.

![32-bit floating point weights compressed to 8-bit integers using roughly a quarter the memory and well supported across hardware](../images/int8-quantization/1785868631258-154821637.png)

*This is exactly what int8 quantization does: it compresses weights into 8-bit integers using roughly a quarter the memory while remaining broadly supported by hardware.*

---

## 1. Introduction

### 1.1 What is it?

Int8 quantization stores each value as an 8 bit signed integer from −128 to 127 (or −127 to 127 for symmetric schemes) plus a scale. It uses half the memory of bf16 or fp16 and a quarter of fp32. There are two main forms. Weight-only int8 (W8A16) stores weights in int8 and converts them back to 16 bit for the multiply. Full int8 (W8A8) also quantizes activations so the matrix multiply itself runs on int8 hardware and adds up the results in 32 bit integers.

### 1.2 Why does it exist?

Int8 has 256 levels which is enough to keep almost all of a well behaved layer's accuracy with simple rounding and no retraining. Nearly every serving chip has fast int8 instructions: NVIDIA tensor cores since the Turing generation Intel and AMD CPUs with VNNI and AMX instructions Arm CPUs and mobile NPUs. That makes int8 the safest first step when a model is too big or too slow in 16 bit.

### 1.3 Why should you learn it?

Int8 shows the core problems of quantization in their simplest form: choosing scales choosing per tensor or per channel and handling outliers. Once these are clear the int4 GPTQ and AWQ lessons that follow are much easier. Int8 also remains the standard format for CPU and mobile deployment through ONNX Runtime LiteRT and OpenVINO.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A shop rounds every price to the nearest rupee. For a ₹450 shirt the rounding does not matter. Now imagine one item in the same bill costs ₹4,50,000 and the shop decides to round everything to the nearest ₹1,000 so the big number fits its register. The shirt becomes ₹0. This is the outlier problem in int8: one huge value sets the scale and every small value next to it is rounded away.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team serves a 13B model in bf16 on 40 GB GPUs. The 26 GB of weights leave too little room for the KV cache at the batch size they need. Int8 weights take 13 GB so the same GPU can hold a much larger KV cache and serve more users with almost the same answers.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The previous lesson introduced scales zero points and granularity. Int8 is where they are first applied to real models and where the first big surprise appears: LLM activations contain a few huge outlier features that break simple int8 quantization.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Int8 | An 8 bit integer with 256 levels. Signed range −128 to 127 |
| Scale | The real value of one integer step. Usually max \|x\| / 127 for symmetric int8 |
| Zero point | Integer offset for asymmetric quantization so that real 0 maps exactly to an integer |
| Dequantization | Converting int8 back to float: x ≈ scale x q (or scale x (q − zero point)) |
| Per tensor or per channel | One scale for the whole weight matrix or one scale per output row. Per channel is the usual choice for weights |
| Per token | One scale per row of activations so each token gets its own range |
| Static or dynamic activation quantization | Static fixes activation scales from calibration data. Dynamic computes them at run time for each input |
| Outlier features | A few hidden dimensions in LLM activations with values tens of times larger than the rest |
| LLM.int8() | The bitsandbytes method that keeps outlier columns in fp16 and quantizes the rest to int8 |
| SmoothQuant | A W8A8 method that moves the outlier scale from activations into weights so both quantize well |

### 3.2 Fundamental principles

Int8 gives 256 levels per scale while int4 covered in the next lesson gives only 16. With 256 levels round to nearest is usually enough for weights if each output channel has its own scale. Activations are harder because their range changes with every input and because LLMs from about 6.7B parameters upward show systematic outlier features. The LLM.int8() paper found that these outliers appear in a handful of the same hidden dimensions across most layers.

![Int8 with 256 possible values as moderate compression compared with int4 with 16 possible values as more aggressive compression](../images/int8-quantization/1785868633694-994591833.png)

*This comparison is exactly the trade-off between int8's balanced accuracy and int4's more extreme memory savings.*

### 3.3 Important components

- Weight quantization: per channel symmetric int8 is the standard and loses very little accuracy.
- Activation quantization: per token dynamic scales or static scales from calibration data.
- Int8 kernels: multiply int8 by int8 and add up results in int32 then rescale to float with the two scales.
- Outlier handling: mixed precision for outlier columns (LLM.int8()) or smoothing that moves scale from activations into weights (SmoothQuant).

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Quantize each weight row to int8 with its own scale = max |row| / 127.
> - For W8A8 choose activation scales: dynamic per token at run time or static from a calibration set.
> - At run time quantize the incoming activations to int8.
> - Multiply int8 by int8 and accumulate in int32 so the sums cannot overflow.
> - Multiply the int32 result by the activation scale and the weight scale to get floats again.

### 4.2 Internal processing

The trick that makes W8A8 work is that scales can be pulled out of the sum. If each activation row has scale a and each weight row has scale w then the dot product of the real values equals a x w x (dot product of the integers). So the expensive inner loop runs on int8 and only one multiply per output converts it back. For weight-only int8 the kernel instead converts weights to 16 bit on the fly and does a normal 16 bit multiply which saves memory but not compute.

![Trained model weights mapped into an 8-bit integer range scale values stored model running using compact integer arithmetic](../images/int8-quantization/1785868635580-246003616.png)

*This flow is exactly how int8 quantization converts a model into a smaller integer-based representation while preserving most of its accuracy.*

### 4.3 Data flow

If one activation column is 60 times bigger than the rest a per token scale is set by that column. The normal values then fall into only a few int8 levels and lose precision. LLM.int8() finds columns above a threshold (6.0 by default) and multiplies them in fp16 while the rest uses int8. SmoothQuant instead divides each activation column by a smoothing factor and multiplies the matching weight row by the same factor. The result is mathematically identical but both sides are now easy to quantize.

![Int8 being widely supported because most CPUs and GPUs have fast int8 instructions offering a good balance of accuracy and compression](../images/int8-quantization/1785868637493-51107025.png)

*This is exactly why int8 quantization became the default safest starting point for most deployment scenarios.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A full precision trained model has int8 quantization applied producing a compact model with broad hardware support deployed efficiently across many serving environments.

![A full precision trained model with int8 quantization applied compact model with broad hardware support deployed efficiently](../images/int8-quantization/1785868639118-798136115.png)

*This end-to-end view is exactly why int8 quantization is such a common first choice for efficient model deployment.*

### 5.2 Component interaction

- The next lesson covers int4 quantization which needs per group scales and smarter methods because it has only 16 levels.
- What is quantization from the previous lesson introduced scale zero point and granularity used here.
- GPTQ and AWQ later in this module can target int8 but are mostly used for int4 weights.
- Post-training quantization at the end of this module covers calibration in more depth.

### 5.3 Scalability considerations

Weight-only int8 halves weight memory everywhere. W8A8 also raises throughput for large batches and long prompts because int8 tensor cores do roughly twice the operations per second of fp16 ones on the same GPU. On H100 and newer GPUs FP8 offers similar speed with an easier number format so many teams now choose FP8 over int8 on those GPUs.

### 5.4 Where it fits in production

Int8 is common for CPU and mobile serving and for GPUs without FP8 support such as A100 T4 and L4 class cards. It is also a safe default whenever a model must lose almost no accuracy.

---

## 6. Examples

### 6.1 Beginner example

Load a model in int8 with bitsandbytes which uses LLM.int8() under the hood. Needs a CUDA GPU and pip install bitsandbytes.

```python
import torch
from transformers import AutoModelForCausalLM, AutoTokenizer, BitsAndBytesConfig

MODEL = "Qwen/Qwen2.5-1.5B-Instruct"

config = BitsAndBytesConfig(load_in_8bit=True, llm_int8_threshold=6.0)
tokenizer = AutoTokenizer.from_pretrained(MODEL)
model = AutoModelForCausalLM.from_pretrained(
    MODEL,
    quantization_config=config,
    device_map="auto",
)

print(f"Memory: {model.get_memory_footprint() / 1e9:.2f} GB")
inputs = tokenizer("Explain int8 quantization in one line:", return_tensors="pt").to(model.device)
with torch.no_grad():
    output = model.generate(**inputs, max_new_tokens=40, do_sample=False)
print(tokenizer.decode(output[0], skip_special_tokens=True))
```

bitsandbytes int8 mainly saves memory. Its mixed precision path is often slower than plain fp16 for generation so use it when memory is the problem and use W8A8 kernels in vLLM or TensorRT-LLM when speed is the goal.

### 6.2 Intermediate example

Make a W8A8 version of a model with a tool such as llm-compressor which applies SmoothQuant and then quantizes weights and activations with a small calibration set. Serve it with vLLM and compare tokens per second and answer quality with the bf16 model at a batch size of 32.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> When the LLM.int8() paper was published in 2022 its authors and Hugging Face showed that the 176B BLOOM model could run inference in int8 with no measurable drop in quality. Its weights needed about half the GPU memory of fp16. The same bitsandbytes integration is what load_in_8bit=True uses today.

---

## 7. Code Implementation

### 7.1 Complete implementation

This runnable script shows the three main int8 ideas with numpy: per tensor versus per channel weight scales a full W8A8 matrix multiply with int32 accumulation and the activation outlier problem with an LLM.int8() style fix.

```python
import numpy as np

rng = np.random.default_rng(0)


def quantize_per_tensor(x):
    scale = np.abs(x).max() / 127
    return np.clip(np.round(x / scale), -127, 127).astype(np.int8), scale


def quantize_per_row(x):
    scale = np.abs(x).max(axis=1, keepdims=True) / 127
    return np.clip(np.round(x / scale), -127, 127).astype(np.int8), scale


def int8_matmul(a, w):
    qa, scale_a = quantize_per_row(a)
    qw, scale_w = quantize_per_row(w)
    accumulator = qa.astype(np.int32) @ qw.astype(np.int32).T
    return accumulator * scale_a * scale_w.T


def relative_error(approx, exact):
    return np.abs(approx - exact).mean() / np.abs(exact).mean()


if __name__ == "__main__":
    W = rng.normal(0, 0.02, size=(256, 512)).astype(np.float32)
    X = rng.normal(0, 1, size=(8, 512)).astype(np.float32)

    W_skewed = W.copy()
    W_skewed[0] *= 20
    q, s = quantize_per_tensor(W_skewed)
    per_tensor = relative_error(q * s, W_skewed)
    q, s = quantize_per_row(W_skewed)
    per_row = relative_error(q * s, W_skewed)
    print(f"Weight error per tensor:  {per_tensor:.4%}")
    print(f"Weight error per channel: {per_row:.4%}")

    exact = X @ W.T
    print(f"W8A8 matmul error: {relative_error(int8_matmul(X, W), exact):.4%}")

    X_outlier = X.copy()
    X_outlier[:, 7] *= 60
    exact = X_outlier @ W.T
    naive = int8_matmul(X_outlier, W)
    outlier_cols = np.abs(X_outlier).max(axis=0) > 6.0
    mixed = (
        int8_matmul(X_outlier[:, ~outlier_cols], W[:, ~outlier_cols])
        + X_outlier[:, outlier_cols] @ W[:, outlier_cols].T
    )
    print("Outlier columns found:", np.flatnonzero(outlier_cols).tolist())
    print(f"W8A8 error with outlier feature:     {relative_error(naive, exact):.4%}")
    print(f"LLM.int8 style mixed precision error: {relative_error(mixed, exact):.4%}")
```

Output:

```text
Weight error per tensor:  17.8514%
Weight error per channel: 0.8184%
W8A8 matmul error: 1.0320%
Outlier columns found: [7]
W8A8 error with outlier feature:     4.7184%
LLM.int8 style mixed precision error: 0.4332%
```

### 7.2 Code explanation

- One weight row is made 20 times larger. With one scale for the whole tensor the other 255 rows use only a few levels and the error is about 18 percent. With one scale per row the error drops below 1 percent.
- int8_matmul quantizes activations per token and weights per row then multiplies int8 values with an int32 accumulator and rescales once. The result is within about 1 percent of the float result.
- Column 7 of the activations is made 60 times larger like an LLM outlier feature. Plain W8A8 error rises to about 4.7 percent.
- The mixed version finds columns with values above 6.0 multiplies them in float and uses int8 for the rest. The error drops to about 0.4 percent. This is the idea behind LLM.int8().
- The relative error with the outlier is measured against a larger exact result so the numbers are not directly comparable with the no outlier case. Compare the last two lines with each other.

### 7.3 Best coding practices

- Use per channel scales for weights. Per tensor int8 is rarely good enough for LLMs.
- Use int32 accumulation for int8 products. int8 sums overflow almost immediately.
- Calibrate static activation scales on data that looks like real traffic including your chat template.
- Use an established library for real models rather than hand written kernels.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- bitsandbytes: LLM.int8() weight quantization through load_in_8bit=True in Transformers.
- llm-compressor: creates W8A8 int8 and FP8 checkpoints with SmoothQuant for vLLM.
- NVIDIA TensorRT-LLM and TensorRT Model Optimizer: int8 SmoothQuant and FP8 on NVIDIA GPUs.
- ONNX Runtime OpenVINO and LiteRT: int8 for CPUs and mobile devices.
- torchao: PyTorch native int8 weight-only and dynamic activation quantization.

### 8.2 Frameworks

vLLM SGLang and TensorRT-LLM serve W8A8 checkpoints with fast int8 kernels on supported GPUs. CPU serving stacks use ONNX Runtime or OpenVINO int8 models.

### 8.3 Tools

lm-evaluation-harness and your own test prompts measure accuracy change. The serving engine's benchmark tools measure throughput at realistic batch sizes. Tools that print per layer activation ranges help you spot outlier channels.

### 8.4 When to use each

Use weight-only int8 when memory is the issue and quality must stay very close to bf16. Use W8A8 int8 for faster large batch serving on GPUs without FP8. Use FP8 on H100 and newer GPUs. Move to int4 only when int8 still does not fit.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Half the weight memory of bf16 with very small accuracy loss when per channel scales are used.
- Fast int8 instructions exist on almost all CPUs GPUs and NPUs.
- W8A8 speeds up compute bound work such as long prompts and large batches.

### 9.2 Drawbacks

- Only a 2x saving over bf16 compared with about 4x for int4.
- Activation outliers in LLMs break naive W8A8 and need LLM.int8() or SmoothQuant.
- bitsandbytes int8 can be slower than fp16 for generation.
- Static activation scales can fail when real inputs differ from the calibration data.

### 9.3 Trade-offs

Int8 gives up some memory saving compared with int4 in exchange for broad hardware support and accuracy that is usually very close to the original. Its main hidden cost is the extra work needed to handle activation outliers.

### 9.4 Common mistakes

- Using per tensor scales for weights.
- Quantizing activations of a large LLM with plain per tensor int8 and getting broken output.
- Expecting load_in_8bit to make generation faster.
- Calibrating with random text instead of prompts that use the model's chat template.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is per channel symmetric int8 for weights and per token dynamic or smoothed static int8 for activations. FP8 is replacing int8 on GPUs that support it.

### 10.2 Optimization techniques

Apply SmoothQuant before W8A8 quantization of LLMs. Keep sensitive layers such as the final output layer and embeddings in 16 bit if they lose too much accuracy.

### 10.3 Performance recommendations

Benchmark at the batch sizes you will serve. Weight-only int8 helps most at batch size 1 and W8A8 helps most at large batches.

---

## 11. Real Company Usage

### 11.1 Google

Google's LiteRT (formerly TensorFlow Lite) offers full integer int8 post-training quantization for running models on Android phones and edge devices.

### 11.2 Hugging Face and bitsandbytes

The LLM.int8() method from the bitsandbytes project was integrated into Hugging Face Transformers in 2022 and powers load_in_8bit=True.

### 11.3 MIT Han Lab

MIT Han Lab with NVIDIA published SmoothQuant in 2022 which made W8A8 int8 practical for large LLMs. Its idea is used in TensorRT-LLM and llm-compressor.

### 11.4 NVIDIA

NVIDIA GPUs have had int8 tensor cores since the Turing generation and TensorRT has long offered int8 calibration for deployment.

### 11.5 Intel

Intel Xeon CPUs include VNNI and AMX instructions for fast int8 math and Intel's OpenVINO toolkit quantizes models to int8 for CPU serving.

### 11.6 Microsoft

Microsoft's ONNX Runtime provides dynamic and static int8 quantization tools that are widely used for CPU inference.

### 11.7 Production architecture

A typical pipeline exports the fine-tuned model quantizes weights per channel to int8 applies SmoothQuant if activations are also quantized calibrates on a few hundred real prompts and compares the result with bf16 before rollout.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Extend the section 7 script into an outlier lab that measures how outliers affect int8 accuracy and how much the fixes recover.

### 12.2 Step-by-step implementation

1. Run the script and then change the outlier factor from 60 to 10 and 200 and record the plain W8A8 error each time.
2. Change the threshold from 6.0 to 3.0 and 20.0 and see how many columns are kept in float.
3. Add a SmoothQuant step: divide each activation column by s = sqrt(max |X col| / max |W col|) and multiply the matching weight column by s before int8_matmul. Compare its error with plain W8A8.
4. If you have a GPU load a 1B to 3B model with load_in_8bit=True and compare memory and output text with bf16.

### 12.3 Production-ready approach

For production use a library to build the int8 model run your own evaluation set and keep the bf16 model as a fallback until the int8 version passes.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are gibberish output after W8A8 quantization of a large model which almost always means activation outliers were not handled. Another is int8 overflow in hand written code that sums in int8 instead of int32. A third is a static scale calibrated on short prompts that clips long real prompts.

### 13.2 Debugging techniques

Compare each layer's output with the bf16 model on the same input to find where the error jumps. Print the maximum absolute activation per channel to find outliers. Try dynamic activation scales to see whether calibration is the problem.

### 13.3 Monitoring

Track task quality against the bf16 baseline throughput per GPU and memory per replica. Recheck quality whenever the prompt format or traffic mix changes since static scales depend on it.

### 13.4 Logging

Log the scheme (W8A16 or W8A8) the granularity the smoothing settings the calibration dataset and the library version for every int8 model.

### 13.5 Security

Load int8 checkpoints in safetensors format from trusted sources and keep the same access rules as the original model.

### 13.6 Cost optimization

Halving weight memory often means one GPU per replica instead of two or a larger KV cache with more users per GPU. Measure cost per thousand tokens to confirm the saving.

---

## 14. Summary

### 14.1 Key takeaways

- Int8 stores values as 8 bit integers with a scale. Half the memory of bf16 and a quarter of fp32.
- Per channel scales for weights and per token scales for activations keep errors small.
- W8A8 multiplies in int8 with int32 accumulation and rescales once per output.

### 14.2 Important points to remember

- LLM activation outliers break naive int8 and are handled by LLM.int8() or SmoothQuant.
- On H100 and newer GPUs FP8 is often preferred over int8.
- The next lesson covers int4 quantization an even more aggressive 4 bit format.

### 14.3 Quick revision

Int8 quantization keeps 256 levels per scale which is enough for weights with per channel scales and for activations once outliers are handled. It halves memory compared with bf16 and with W8A8 kernels also speeds up compute. The next lesson covers int4 quantization an even more aggressive 4 bit format.

