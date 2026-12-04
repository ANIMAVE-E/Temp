# AWQ

*AI Engineer › Fine-Tuning › Quantization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/awq

The previous lesson covered GPTQ compensating for quantization error layer by layer. This lesson covers AWQ Activation-aware Weight Quantization a different calibrated technique that identifies and protects the most important weights before quantizing the rest.

![All model weights with the most important ones identified and protected while quantizing the rest aggressively](../images/awq/1785868920103-562577963.png)

*This is exactly what AWQ does: it identifies the model's most important weights protects them and quantizes the rest more aggressively.*

---

## 1. Introduction

### 1.1 What is it?

AWQ Activation-aware Weight Quantization is a weight only post-training method from MIT's Han Lab (Lin and others 2023 best paper at MLSys 2024). It looks at the activations that flow into each layer and finds the small set of weight channels that matter most. It then protects those channels with a per channel scale before rounding every weight to 4 bits. The usual setting is W4A16 which means 4 bit weights and 16 bit activations with one scale per group of 128 weights.

### 1.2 Why does it exist?

AWQ exists because not all weights are equal. The paper found that keeping only about 0.1% to 1% of weight channels in FP16 recovered most of the accuracy lost by int4 rounding. The surprise was that the important channels are the ones that see large activations and not the ones with large weights. Keeping a few channels in FP16 makes a mixed precision model that hardware hates so AWQ finds a trick that protects them while every weight stays int4.

### 1.3 Why should you learn it?

Many 4 bit checkpoints you will download from the Hugging Face Hub are AWQ checkpoints and serving engines such as vLLM and TensorRT-LLM run them with fast int4 kernels. Knowing how AWQ works tells you why it needs calibration data and why it rarely overfits to that data and how to choose between AWQ and GPTQ for your own model.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a Mumbai local train at rush hour. A few doors carry most of the crowd so the railway puts extra staff and wider grab bars at exactly those doors and leaves the quieter doors as they are. Every door still exists and the train still runs the same route. AWQ does the same with weight channels. It finds the few channels that carry the biggest activations and gives them extra protection through a scale while every weight still ends up in int4.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team in Bengaluru wants to serve a 7B chat model on one 24 GB GPU. FP16 weights alone take about 14 GB which leaves little room for the KV cache. Naive int4 rounding fits easily but answers get noticeably worse. AWQ gives them 4 bit weights of about 4 GB with accuracy close to FP16 after a calibration run that takes minutes on one GPU.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> GPTQ from the previous lesson quantizes one column at a time and updates the remaining weights to cancel the error using second order information. AWQ does no weight updates at all. It only searches for a good scale per input channel which is quicker and depends less on the exact calibration set.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| AWQ | Activation-aware Weight Quantization which protects salient weight channels with per channel scaling before int4 rounding |
| Salient channel | An input channel whose weights matter most for the output because the activations feeding it are large |
| Activation magnitude | The average absolute value of the inputs reaching one channel measured on calibration data |
| Per channel scale s | A factor that multiplies a channel's weights and divides the matching activations so the layer output is unchanged before rounding |
| Group size | How many weights share one quantization scale and zero point. AWQ usually uses 128 |
| W4A16 | 4 bit weights with 16 bit activations. Weights are dequantized on the fly inside the matrix multiply kernel |

### 3.2 Fundamental principles

A linear layer computes y = W x. AWQ multiplies input channel j of W by a scale s_j and divides input x_j by the same s_j. The product W x is unchanged in exact arithmetic. After rounding though the scaled weights of a salient channel have a smaller relative rounding error because their share of the group's range grows while the absolute rounding step barely moves. Dividing x_j by s_j then shrinks that error further on the way out. GPTQ fixes error after rounding. AWQ reshapes the weights before rounding so that less error lands on the channels that matter.

![GPTQ compensating for error after each weight compared with AWQ identifying important weights before quantizing](../images/awq/1785868922281-73637190.png)

*This comparison is exactly the difference in philosophy between these two leading calibrated quantization methods.*

### 3.3 Important components

- Activation statistics: the mean absolute value of each input channel measured on calibration data. This is the signal AWQ uses to rank channels.
- Per channel scale s: a number multiplied into a weight column and divided out of the matching input so the layer output stays the same in exact arithmetic.
- Grid search over alpha: AWQ tries s = mean|x| to the power alpha for a few alpha values and keeps the one with the lowest output error for that layer.
- Group quantizer: plain round to nearest int4 with one scale (and usually a zero point) per group of 128 weights.
- Calibration data: a few hundred samples that look like real traffic. AWQ only needs averages from them so it is less sensitive to their exact content than GPTQ.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Run a few hundred calibration samples through the model one transformer block at a time.
> - Record the mean absolute activation of every input channel for each linear layer.
> - For each layer try scales s = mean|x| to the power alpha on a small grid of alpha values.
> - For each alpha multiply weight columns by s then quantize to int4 and measure the layer output error against FP16.
> - Keep the best scale and fold 1/s into the previous operator such as the LayerNorm or the previous linear layer.
> - Optionally search a clipping range for each group then save the int4 weights scales and zero points.

### 4.2 Internal processing

AWQ runs one layer block at a time. It feeds a small calibration set through the model and records the mean absolute activation for every input channel. For each linear layer it tries scales of the form s = mean|x| raised to a power alpha for alpha from 0 to 1 on a grid of about 20 points. For every alpha it scales the weights then quantizes them then measures the error of the layer's output against the FP16 output. It keeps the alpha with the lowest error. The 1/s factor on the activations is folded into the previous operator such as the RMSNorm weight or the previous linear layer so inference pays nothing extra. AWQ can also clip weight ranges slightly to cut rounding error further.

![Activations analyzed using calibration data important weights identified scaled to reduce error whole model quantized with less accuracy loss](../images/awq/1785868923930-845678252.png)

*This flow is exactly how AWQ decides which weights deserve extra care before the quantization process actually happens.*

### 4.3 Data flow

Weights tied to large activations matter more because their rounding error gets multiplied by those large inputs. A channel that sees inputs 25 times larger than its neighbours turns a tiny weight error into a large output error. Because AWQ only needs average activation size per channel and not a full Hessian like GPTQ it needs fewer calibration samples and is less likely to overfit them. The paper reports good results with about 128 samples of 512 tokens.

![AWQ focusing on activation magnitude because weights tied to large activations matter more protecting them preserving more accuracy](../images/awq/1785868925694-113229851.png)

*This is exactly the insight that makes AWQ an effective and often faster alternative to GPTQ.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The diagram shows the full path. An FP16 model and a small calibration set go into the AWQ search. The search outputs per channel scales which are folded into the weights and the previous operators. The scaled weights are then rounded to int4 in groups and saved as a checkpoint that a serving engine loads with AWQ kernels.

![A trained large language model with AWQ identifying and protecting important weight channels quantized to int4 with strong accuracy](../images/awq/1785868927364-312904785.png)

*This end-to-end view is exactly how AWQ produces a high-quality efficient int4 model ready for deployment.*

### 5.2 Component interaction

- The next lesson covers GGUF a common file format for quantized models.
- This connects directly to GPTQ covered in the previous lesson as an alternative calibrated quantization approach.
- It also connects to int4 quantization covered earlier in this module as the precision level AWQ commonly targets.

### 5.3 Scalability considerations

AWQ quantizes one block at a time so memory needs stay close to one block's activations plus the weights of that block. A 7B model usually finishes in minutes and a 70B model in well under a couple of hours on one large GPU. GPTQ is typically slower on the same model because of its Hessian based column updates.

### 5.4 Where it fits in production

In production AWQ is mostly an offline build step. You quantize once then upload the checkpoint and serve it with an engine that has AWQ kernels. vLLM uses Marlin kernels for AWQ on recent NVIDIA GPUs and Hugging Face Transformers and Text Generation Inference load AWQ checkpoints directly. Because AWQ is weight only it helps most when decoding is memory bound which is the common case for chat with small batches.

---

## 6. Examples

### 6.1 Beginner example

Run the numpy code in section 7 on a weight matrix with two outlier input channels. It shows naive int4 rounding against AWQ scaling and prints the output error of both.

### 6.2 Intermediate example

Download an AWQ checkpoint such as Qwen/Qwen2.5-7B-Instruct-AWQ and a GPTQ int4 version of the same model. Measure perplexity on a held out set and tokens per second in vLLM for both before choosing one.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team serving a support assistant for Hindi and English queries quantizes its fine tuned 8B model with AWQ using 256 real support chats as calibration data. They compare it with the FP16 model on their own evaluation set and ship the AWQ build only after the drop stays within one point.

---

## 7. Code Implementation

### 7.1 Complete implementation

This numpy script builds a weight matrix where two input channels see activations 25 times larger than the rest. It quantizes to int4 with group size 32 first without scaling (alpha 0) and then runs the AWQ grid search over alpha. The 1/s is applied to the dequantized weights which is the same as dividing the activations.

```python
import numpy as np

rng = np.random.default_rng(0)

def quantize_int4(w, group_size=32):
    out = np.empty_like(w)
    for start in range(0, w.shape[1], group_size):
        g = w[:, start:start + group_size]
        scale = np.abs(g).max(axis=1, keepdims=True) / 7
        out[:, start:start + group_size] = np.clip(np.round(g / scale), -8, 7) * scale
    return out

d_in, d_out = 64, 32
W = rng.normal(0, 1, (d_out, d_in))
X = rng.normal(0, 1, (256, d_in))
X[:, [5, 40]] *= 25

Y = X @ W.T
act_mag = np.abs(X).mean(axis=0)

def output_error(alpha):
    s = act_mag ** alpha
    W_q = quantize_int4(W * s) / s
    return np.mean((X @ W_q.T - Y) ** 2)

naive = output_error(0.0)
alphas = np.linspace(0, 1, 11)
errors = [output_error(a) for a in alphas]
best = alphas[int(np.argmin(errors))]

print("Salient input channels:", np.argsort(act_mag)[-2:].tolist())
print(f"Naive int4 output error: {naive:.3f}")
print(f"AWQ best alpha: {best:.1f}")
print(f"AWQ int4 output error: {min(errors):.3f}")

```

Running the file prints this.

```text
Salient input channels: [40, 5]
Naive int4 output error: 9.984
AWQ best alpha: 0.4
AWQ int4 output error: 2.264
```

Scaling by activation size cut the output error by more than four times while every weight stayed in int4. Channels 40 and 5 are the two we made salient and the search found them from activation statistics alone.

### 7.2 Code explanation

- quantize_int4 does symmetric round to nearest int4 with one scale per group of weights in every row.
- act_mag is the mean absolute activation per input channel which is the only statistic AWQ needs from calibration data.
- output_error scales the weights by s = act_mag ** alpha then quantizes them then undoes the scale and compares the layer output with the FP16 output.
- alpha 0 means s = 1 which is plain round to nearest. The grid search picks the alpha with the lowest output error exactly as AWQ does per layer.

### 7.3 Best coding practices

- Use a maintained tool such as llm-compressor from the vLLM project to quantize real models. The original AutoAWQ library has been archived and its authors point users to llm-compressor.
- Use 128 to 512 calibration samples that look like your real traffic including the languages your users write in.
- Keep lm_head and embedding layers out of quantization as most AWQ recipes do.

To serve a ready AWQ checkpoint you can use vLLM. This needs a CUDA GPU and downloads the model so it is shown here for reference only.

```python
from vllm import LLM, SamplingParams

llm = LLM(model="Qwen/Qwen2.5-7B-Instruct-AWQ")
params = SamplingParams(temperature=0.2, max_tokens=80)

outputs = llm.generate(["Explain UPI in two lines for a new engineer."], params)
print(outputs[0].outputs[0].text)
```

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- llm-compressor from the vLLM project which provides an AWQModifier recipe and saves checkpoints in the compressed-tensors format.
- AutoAWQ the original community library. It is archived now but many older checkpoints on the Hub were made with it.
- Hugging Face Transformers which loads AWQ checkpoints with from_pretrained when a supported backend is installed.

### 8.2 Frameworks

vLLM SGLang Text Generation Inference and NVIDIA TensorRT-LLM all run AWQ int4 models. You will meet these engines again in the inference module.

### 8.3 Tools

Perplexity on a held out set plus a task specific evaluation such as lm-evaluation-harness tell you how much quality the quantized model lost. Measure throughput in the engine you will deploy with.

### 8.4 When to use each

Use AWQ when you need weight only int4 for GPU serving and want a fast calibration that generalises across domains. Try GPTQ as well when you have time since either can win on a given model. Use GGUF from the next lesson when the target is a laptop or CPU with llama.cpp.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Calibration is fast because there are no weight updates only a small scale search per layer.
- It needs few calibration samples and generalises well to domains outside the calibration set.
- 4 bit weights cut memory to roughly a quarter of FP16 and speed up memory bound decoding.

### 9.2 Drawbacks

- It is weight only so it does not speed up compute bound prefill with large batches the way int8 or FP8 activation quantization can.
- At 3 bits and below accuracy drops faster and other methods may do better.
- It may not beat GPTQ on every model and task so measure both.

### 9.3 Trade-offs

AWQ trades GPTQ's per weight error compensation for a cheap search over one scale per channel. That makes it faster to run and more robust to the choice of calibration data while accuracy at 4 bits is usually close.

### 9.4 Common mistakes

- Assuming AWQ always beats GPTQ without testing both on your model and task.
- Calibrating a chat model on plain web text instead of prompts formatted with its chat template.
- Comparing models on perplexity alone and skipping a task evaluation such as your own question set.
- Loading an AWQ checkpoint on a GPU or engine without AWQ kernels and then wondering why it is slow.

---

## 10. Best Practices

### 10.1 Industry standards

Most teams quantize weights to 4 bits with group size 128 and a zero point which is also the default in most AWQ tools. They keep an FP16 or BF16 copy as the reference and accept the int4 model only when its scores on an internal evaluation set stay within an agreed margin such as one or two points.

### 10.2 Optimization techniques

Use calibration text that matches real inputs including the chat template and the languages your users write in. Try group size 64 if 128 loses too much accuracy since smaller groups cost a little memory but cut rounding error. Leave sensitive parts such as the lm_head and embeddings in higher precision which most recipes do by default.

### 10.3 Performance recommendations

Serve AWQ models with an engine that has fused int4 kernels such as Marlin in vLLM. The biggest speed gain shows up in decoding at small batch sizes where reading weights from memory is the bottleneck. At very large batch sizes compute dominates and FP8 or int8 activation quantization may give better throughput.

---

## 11. Real Company Usage

### 11.1 MIT Han Lab

The method was published by MIT's Han Lab in 2023 and won the best paper award at MLSys 2024. The lab also released TinyChat to run AWQ models on edge devices.

### 11.2 Hugging Face

The Hugging Face Hub hosts a large number of AWQ checkpoints and Transformers and Text Generation Inference load them directly.

### 11.3 Model publishers

Some model teams ship official AWQ builds. The Qwen team for example publishes checkpoints such as Qwen2.5-7B-Instruct-AWQ next to the full precision models.

### 11.4 vLLM

vLLM supports AWQ with Marlin int4 kernels and its llm-compressor project now maintains AWQ quantization recipes.

### 11.5 NVIDIA

NVIDIA TensorRT-LLM and the TensorRT Model Optimizer support INT4 AWQ as a weight only quantization mode.

### 11.6 Cloud platforms

Managed inference services that run vLLM or TGI underneath can serve AWQ checkpoints. Check each provider's documentation for the exact formats it supports.

### 11.7 Production architecture

A typical pipeline has three stages. A build job quantizes the fine tuned model with AWQ and saves it to a model registry. An evaluation job compares it with the FP16 model and with a GPTQ build on the same test set. The serving layer then loads the winning checkpoint in vLLM or TGI behind the usual API gateway.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small script that quantizes one linear layer of a real small model such as GPT-2 to int4 with and without AWQ scaling and compares the layer output error.

### 12.2 Step-by-step implementation

1. Load GPT-2 with Transformers and register a forward hook on one MLP layer to capture its inputs on 64 calibration sentences.
2. Compute the mean absolute activation per input channel.
3. Reuse quantize_int4 and output_error from section 7 on the real weight and inputs and search alpha.
4. Plot output error against alpha and note which channels got the largest scales.

### 12.3 Production-ready approach

For a real model use llm-compressor with its AWQ recipe on a few hundred samples from your own traffic. Save the checkpoint and load it in vLLM. Compare it with the FP16 model and a GPTQ build on the same evaluation set and record memory use and tokens per second before choosing what to deploy.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is quantizing a chat model with plain web text as calibration data. Activation statistics then differ from real prompts with the chat template. Another is a checkpoint that loads but runs slowly because the engine fell back to a generic kernel when the GPU did not support the fast AWQ kernel.

### 13.2 Debugging techniques

If quality drops compare the AWQ model with FP16 on the same prompts and check perplexity first. Then check the quantization config in the checkpoint for bits group size and zero point and make sure the engine log shows the expected AWQ kernel.

### 13.3 Monitoring

After deployment sample real prompts and compare answers from the AWQ model with the FP16 reference from time to time. Track user feedback such as thumbs down rates and watch for drops on specific languages or task types that the calibration set may have missed.

### 13.4 Logging

Store the calibration dataset version the bits group size and zero point setting the tool and its version alongside every quantized checkpoint. When quality regresses later this record tells you exactly how the model was built.

### 13.5 Security

A quantized model carries the same knowledge as the original so give it the same access controls and licence checks. Download third party AWQ checkpoints only from trusted publishers and prefer safetensors files which cannot run code when loaded.

### 13.6 Cost optimization

An int4 7B model needs roughly 4 GB for weights against about 14 GB in FP16. That often lets you move from a large GPU to a smaller and cheaper one or run more replicas per GPU. Calibration itself takes minutes so the one time cost is small.

---

## 14. Summary

### 14.1 Key takeaways

- AWQ protects salient weight channels chosen by activation size using a per channel scale and keeps every weight in int4.
- The scale search over alpha needs no weight updates so calibration is fast and robust to the calibration set.
- It is weight only W4A16 and usually uses group size 128.

### 14.2 Important points to remember

- Benchmark AWQ against GPTQ for a specific model before choosing one.
- Use calibration data that reflects real deployment usage.
- The next lesson covers GGUF a common file format for quantized models.

### 14.3 Quick revision

AWQ scales salient input channels up and their activations down by the same factor so rounding hurts them less. It picks the scale per layer with a small grid search on calibration data and keeps all weights in int4. The next lesson covers GGUF a common file format for quantized models.

