# Inference

*AI Engineer › Deep Learning Fundamentals › Large Language Models (LLMs)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/inference

The previous lesson covered prompting which is writing the text sent into a model. This lesson covers inference which is the process of running the trained model on that input to produce output.

![A trained model run on new input to produce a prediction or output](../images/inference/1785844124386-345187894.png)

*This is exactly what inference is: actually running a trained model to get a real prediction or output.*

---

## 1. Introduction

### 1.1 What is it?

Inference is the process of running a trained model on some input to produce an output without changing the model's weights.

### 1.2 Why does it exist?

Inference exists because a trained model needs a defined process for actually being used separate from the training process that created it.

### 1.3 Why should you learn it?

Inference is what happens every single time a language model is actually used in an application making it essential to understand for building real products.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A chef finishes learning recipes during training then actually cooks meals for customers afterward without relearning anything new each time. Inference is like this cooking phase using an already-trained model to produce results without changing what it has learned.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team has a trained language model and needs a reliable efficient way to actually use it to answer user requests. Inference is exactly this process running the already-trained model to produce useful output for each request.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a clear inference process there would be no defined way to actually use a trained model to generate responses for real users.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Inference | Running a trained model on input to produce output without updating its weights |
| Prefill | The first phase of LLM inference. The whole prompt is processed in one parallel pass and the KV cache is filled |
| Decode | The second phase. New tokens are generated one per forward pass using the KV cache |
| Time to first token (TTFT) | How long the user waits before the first output token appears. Mostly set by prefill |
| Tokens per second | How fast tokens stream out during decode. Its inverse is the time per output token |
| Throughput | Total tokens or requests served per second across all users |
| Inference server | A system that hosts a trained model and handles incoming requests for it such as vLLM |

### 3.2 Fundamental principles

Prompt text gets tokenized. It runs through the model. Tokens generate step by step. The result decodes back into text.

![Prompt text being tokenized run through the model generating tokens step by step and decoding back into text](../images/inference/1785775434389-213130509.png)

*This full pipeline from prompt to final text is exactly what happens during a single inference request.*

### 3.3 Important components

- A tokenizer covered in earlier lessons converting text into tokens the model can process.
- The trained model itself performing next-token prediction covered in an earlier lesson.
- A decoding strategy such as greedy choice or sampling that picks each new token.
- A decoder step converting generated token IDs back into readable text.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Receive a prompt as input text.
> - Tokenize the prompt into token IDs.
> - Run the model repeatedly to generate new tokens one at a time using next-token prediction.
> - Decode the generated token IDs back into readable text and return it as the final output.

### 4.2 Internal processing

Internally LLM inference has two phases. In prefill the model reads the whole prompt in one parallel forward pass and stores the attention keys and values of every prompt token in the KV cache. In decode it generates one token per forward pass and each pass only processes the newest token while reading the cache. Prefill is limited by raw compute. Decode is usually limited by memory bandwidth because every step must read all the model weights to produce just one token. Throughout both phases the weights stay fixed unlike training which updates them after every batch.

### 4.3 Data flow

A prompt flows through tokenization into the model through repeated generation steps and finally through decoding to produce the final text output.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Training adjusts model weights on data. Inference uses a fixed model to produce output. The two phases have very different needs. Training stores activations and gradients for backpropagation and runs on large GPU clusters for weeks. Inference needs only the weights plus the KV cache and must answer each request in seconds. That is why the same model is often served in lower precision such as 8 bit or 4 bit quantised weights.

![Training adjusting model weights on data and inference using a fixed model to produce output as two different phases](../images/inference/1785775435800-438178113.png)

*Every model covered throughout this course goes through exactly this training phase first then this inference phase whenever it is actually used.*

### 5.2 Component interaction

- Inference relies on the tokenization covered in earlier lessons to prepare input text.
- It repeatedly applies next-token prediction covered in an earlier lesson to generate output.
- Temperature covered in the next lesson and the top k top p and beam search lessons after it decide exactly how each generated token is chosen during inference.

### 5.3 Scalability considerations

Serving many users at once is mostly a memory problem. Each active request keeps its own KV cache on the GPU. Inference servers use continuous batching (adding and removing requests from a running batch at every step) and paged KV cache memory so one GPU can serve many conversations. More users per GPU raises throughput but can lower each user's tokens per second.

### 5.4 Where it fits in production

Every user-facing interaction with a deployed language model triggers an inference request behind the scenes.

---

## 6. Examples

### 6.1 Beginner example

Checking the two settings every inference script depends on: evaluation mode and gradient tracking.

The check below shows two facts used in every inference script. A model loaded with from_pretrained is already in evaluation mode. A direct forward call still tracks gradients unless you switch it off.

```python
import torch
from transformers import AutoModelForCausalLM

model = AutoModelForCausalLM.from_pretrained("gpt2")
print("Training mode after loading:", model.training)

ids = torch.tensor([[464, 3797, 3332]])
logits = model(ids).logits
print("Tracks gradients without no_grad:", logits.requires_grad)

with torch.inference_mode():
    logits = model(ids).logits
print("Tracks gradients inside inference_mode:", logits.requires_grad)

```

Output:

```text
Training mode after loading: False
Tracks gradients without no_grad: True
Tracks gradients inside inference_mode: False

```

Gradient tracking stores extra data for backpropagation which inference never uses. torch.inference_mode() switches it off and is slightly faster than torch.no_grad().

### 6.2 Intermediate example

Measuring how inference latency changes as the requested output length increases.

The script below measures how long generation takes for different output lengths. It runs one warm up call first because the first call includes one time setup. min_new_tokens forces the exact length so the runs are comparable.

```python
import time
from transformers import AutoModelForCausalLM, AutoTokenizer

tokenizer = AutoTokenizer.from_pretrained("gpt2")
model = AutoModelForCausalLM.from_pretrained("gpt2")
inputs = tokenizer("Mumbai is a city where", return_tensors="pt")

model.generate(**inputs, max_new_tokens=5, do_sample=False, pad_token_id=tokenizer.eos_token_id)

for n in [10, 40, 160]:
    start = time.perf_counter()
    out = model.generate(
        **inputs,
        max_new_tokens=n,
        min_new_tokens=n,
        do_sample=False,
        pad_token_id=tokenizer.eos_token_id,
    )
    seconds = time.perf_counter() - start
    generated = out.shape[1] - inputs["input_ids"].shape[1]
    print(f"{generated:4d} tokens  {seconds:5.2f} s  {generated / seconds:6.1f} tokens/s")

```

Example output on a laptop CPU (your numbers will differ):

```text
  10 tokens   0.10 s   104.6 tokens/s
  40 tokens   0.37 s   107.1 tokens/s
 160 tokens   1.72 s    93.0 tokens/s

```

Total time grows roughly in line with the number of output tokens because each token needs its own forward pass. The speed per token stays roughly constant and dips a little as the KV cache grows. This is why long answers feel slow and why APIs cap the maximum output tokens.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Every message sent to a chat assistant triggers an inference request. The server first runs prefill on the system prompt conversation history and new message then streams decoded tokens back to the browser as they are produced. The model weights are never updated by the conversation.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example running inference with GPT-2 using greedy decoding so the result is repeatable.

```python
from transformers import AutoModelForCausalLM, AutoTokenizer

tokenizer = AutoTokenizer.from_pretrained("gpt2")
model = AutoModelForCausalLM.from_pretrained("gpt2")

prompt = "The future of artificial intelligence is"
inputs = tokenizer(prompt, return_tensors="pt")

output_ids = model.generate(
    **inputs,
    max_new_tokens=20,
    do_sample=False,
    pad_token_id=tokenizer.eos_token_id,
)

print(tokenizer.decode(output_ids[0], skip_special_tokens=True))

```

Output:

```text
The future of artificial intelligence is uncertain.

"We're not sure what the future will look like," said Dr. Michael

```

### 7.2 Code explanation

- from_pretrained already returns the model in evaluation mode (model.training is False) so dropout is switched off.
- generate already runs without gradient tracking because the method is wrapped in torch.no_grad.
- Passing **inputs gives generate both input_ids and attention_mask and pad_token_id silences GPT-2's missing pad token warning.
- do_sample=False picks the most likely token at every step. Sampling settings are covered from the next lesson onward.

### 7.3 Best coding practices

- When you call the model directly (for scoring or embeddings) wrap the call in torch.inference_mode() or torch.no_grad() so no gradient graph is built.
- Measure time to first token and tokens per second separately because they have different causes and fixes.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers for simple inference through its generate method.
- vLLM and SGLang open source LLM servers with continuous batching and paged KV cache and an OpenAI compatible API.
- NVIDIA TensorRT-LLM and Triton Inference Server for optimised GPU serving.
- llama.cpp and Ollama for running quantised models on laptops and CPUs.

### 8.2 Frameworks

Dedicated inference serving frameworks exist specifically to handle high-volume low-latency production inference requests efficiently.

### 8.3 Tools

Benchmark tools that ship with vLLM and similar servers measure time to first token tokens per second and throughput under load so you can size hardware before launch.

### 8.4 When to use each

Use simple library-based inference for development and testing. Use specialized inference servers for production workloads needing high throughput and low latency.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Reuses a trained model efficiently across many requests without retraining.
- Can be optimized independently of training using specialized inference hardware and techniques.

### 9.2 Drawbacks

- Inference for large models can be computationally expensive especially at high request volumes.
- Generation speed is limited by the step by step nature of autoregressive generation covered in the Generative Models module.

### 9.3 Trade-offs

Faster inference often requires more specialized sometimes more expensive infrastructure creating a trade-off between speed and cost.

### 9.4 Common mistakes

- Calling the model directly for scoring without torch.inference_mode() or torch.no_grad() which wastes memory on gradient tracking.
- Not accounting for inference latency when designing real-time user-facing applications.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice uses dedicated inference serving infrastructure for production workloads separate from the training environment.

### 10.2 Optimization techniques

Use a KV cache (on by default in generate) and batch many requests together on the server. Quantising weights to 8 or 4 bits cuts memory and often speeds up decode because less data has to be read per token. Speculative decoding where a small draft model proposes tokens and the big model verifies them can further cut latency.

### 10.3 Performance recommendations

Continuously monitor inference latency and throughput in production adjusting infrastructure as demand changes.

---

## 11. Real Company Usage

### 11.1 Google

Google serves Gemini on its own TPU chips and has published research on efficient inference such as speculative decoding which it has said is used in some Google products.

### 11.2 OpenAI

OpenAI's API reports input and output token usage for every request and prices output tokens higher than input tokens which reflects the extra cost of the step by step decode phase.

### 11.3 Meta

Meta's Llama models are widely served with open source engines such as vLLM and llama.cpp and Meta provides quantised versions for on device inference.

### 11.4 vLLM project

vLLM started at UC Berkeley and introduced PagedAttention which stores the KV cache in fixed size blocks like operating system memory pages. It is now one of the most widely used open source LLM inference servers.

### 11.5 Amazon

Amazon designed its Inferentia chips specifically for inference and offers them through EC2 Inf2 instances alongside managed model hosting in Bedrock and SageMaker.

### 11.6 Microsoft

Microsoft open sourced ONNX Runtime which is used to run models efficiently on CPUs GPUs and other hardware including the small Phi models on devices.

### 11.7 Production architecture

A typical production system routes user requests to an inference server that runs the trained model and returns generated output efficiently.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a simple inference service that accepts a prompt and returns generated text measuring its latency.

### 12.2 Step-by-step implementation

1. Load a pretrained language model and set it to evaluation mode.
2. Accept a prompt as input and tokenize it.
3. Run inference to generate a response measuring how long it takes.
4. Return the generated text along with the measured latency.

### 12.3 Production-ready approach

A production-ready approach uses a dedicated inference server with batching and caching continuously monitoring latency and throughput.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is calling the model directly in a loop without torch.inference_mode() and keeping the outputs in a list. Every stored tensor then holds on to its gradient graph so memory keeps growing. Another is measuring only total time and missing that a long prompt makes time to first token slow even when tokens per second is fine.

### 13.2 Debugging techniques

If inference feels slow split the time into prefill and decode. A slow first token points to a long prompt or an overloaded server queue. Slow streaming points to a model too large for the GPU memory bandwidth where quantisation or a smaller model helps.

### 13.3 Monitoring

Monitor inference latency and error rates continuously in production since these directly affect user experience.

### 13.4 Logging

Log inference latency and output length for each request helping identify performance bottlenecks.

### 13.5 Security

Validate and sanitize inputs before inference preventing malformed or malicious requests from disrupting the service.

### 13.6 Cost optimization

Batching multiple inference requests together when possible improves hardware utilization and reduces per-request cost.

---

## 14. Summary

### 14.1 Key takeaways

- Inference runs a trained model on input to produce output without updating its weights.
- It reuses the tokenization and next-token prediction processes covered in earlier lessons.
- Production inference often requires specialized infrastructure for speed and efficiency.

### 14.2 Important points to remember

- Inference and training are two distinct phases in a model's lifecycle.
- LLM inference has a parallel prefill phase and a step by step decode phase.
- The next lesson covers temperature which controls how random each chosen token is.

### 14.3 Quick revision

Inference runs a trained model on input text to produce output using fixed weights. For LLMs it has a prefill phase that reads the prompt and a decode phase that generates one token per step. The next lesson covers temperature which controls how each token is chosen from the predicted probabilities during inference.

