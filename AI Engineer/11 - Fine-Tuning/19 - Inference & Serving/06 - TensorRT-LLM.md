# TensorRT-LLM

*AI Engineer › Fine-Tuning › Inference & Serving* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/tensorrt-llm

The previous lesson covered model export and the formats different engines expect. This lesson covers TensorRT-LLM. It is NVIDIA's open source library for running large language models as fast as possible on NVIDIA GPUs.

![A model exported for NVIDIA hardware compiled by TensorRT-LLM into a highly optimized engine achieving maximum inference speed on NVIDIA GPUs](../images/tensorrt-llm/1785874050390-167037548.png)

*This is exactly what TensorRT-LLM does: it compiles a model into a highly optimized engine specifically for NVIDIA GPUs achieving maximum possible inference speed.*

---

## 1. Introduction

### 1.1 What is it?

TensorRT-LLM is an open source library from NVIDIA for LLM inference on NVIDIA GPUs. It takes a Hugging Face style checkpoint and runs it with hand tuned GPU kernels for attention and matrix multiplication. It adds serving features such as in-flight batching and a paged KV cache and supports low precision formats such as FP8 and INT4.

Older releases always compiled the model into a TensorRT engine file for one GPU type with the trtllm-build command. Since version 1.0 the default path is a PyTorch based runtime driven by a simple Python LLM API and a trtllm-serve command. Both paths still use NVIDIA's optimised kernels.

### 1.2 Why does it exist?

Generic PyTorch inference leaves a lot of GPU speed unused. It launches many small kernels and wastes memory on padding. NVIDIA knows its own hardware in detail so it ships fused kernels and FP8 or FP4 paths that use the Tensor Cores in Hopper and Blackwell GPUs. TensorRT-LLM packages that work so teams do not have to write CUDA themselves.

### 1.3 Why should you learn it?

When you pay for H100 or newer GPUs every extra token per second lowers your cost. TensorRT-LLM is also the engine inside NVIDIA NIM containers and a common backend for Triton Inference Server. You will meet it in many enterprise deployments.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A race car custom-built and tuned for one specific track will outperform a general-purpose car on that track even though it is far less flexible elsewhere. TensorRT-LLM is this same kind of specialized hardware-tuned tool.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A fintech support bot serves lakhs of chats a day on rented H100 GPUs. Moving from plain transformers generation to an optimised engine with FP8 weights and in-flight batching lets the same traffic run on fewer GPUs.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> vLLM from the Open Source Model APIs module is flexible and runs on several GPU vendors. TensorRT-LLM goes deeper on NVIDIA only. Teams that have committed to NVIDIA hardware use it to get the most out of each GPU.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| TensorRT-LLM | NVIDIA's open source library for optimised LLM inference on NVIDIA GPUs |
| Engine | A compiled model file built by trtllm-build for one GPU architecture and TensorRT version (older workflow) |
| LLM API | The Python interface (from tensorrt_llm import LLM) that loads a checkpoint and generates text |
| trtllm-serve | A command that starts an OpenAI compatible HTTP server for a model |
| In-flight batching | Adding new requests to the running batch as soon as other requests finish. vLLM calls this continuous batching |
| FP8 and NVFP4 | Low precision number formats supported by Hopper and Blackwell Tensor Cores |

### 3.2 Fundamental principles

vLLM supports several hardware vendors and has a very broad model list. TensorRT-LLM is tuned only for NVIDIA GPUs and in return can reach very high throughput on them. On many popular models the gap between the two engines is small so always benchmark on your own workload.

![vLLM offering flexible broad hardware compatibility compared with TensorRT-LLM being deeply optimized specifically for NVIDIA GPUs](../images/tensorrt-llm/1785874055939-432250538.png)

*This comparison is exactly the trade-off between general-purpose flexibility and hardware-specific maximum performance.*

### 3.3 Important components

- Optimised kernels for attention and GEMM that run on Tensor Cores.
- A paged KV cache that stores attention keys and values in fixed size blocks to avoid wasted memory.
- An in-flight batching scheduler that keeps the GPU busy.
- Quantisation support such as FP8 and INT4 AWQ and NVFP4 on Blackwell.
- Tensor and pipeline parallelism to split very large models across GPUs.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Start with a merged Hugging Face checkpoint from the previous lesson.
> - Optionally quantise it to FP8 or INT4 with NVIDIA's quantisation tools.
> - Load it with the LLM API or start trtllm-serve. In the older flow run trtllm-build first to create an engine.
> - Send requests. The scheduler batches them in flight and the kernels generate tokens.
> - Benchmark throughput and latency against your current engine.

### 4.2 Internal processing

At load time TensorRT-LLM maps the checkpoint into its own model definition and allocates the paged KV cache from free GPU memory. At run time each step takes all active requests and runs one forward pass for the whole batch. Prefill for new prompts and decode for running requests can share the step. Finished requests leave and waiting requests join on the next step so slots are rarely idle.

![Exported model weights compiled into a hardware-specific optimized engine running with kernel-level optimizations maximum inference speed achieved](../images/tensorrt-llm/1785874059178-551645253.png)

*This flow is exactly how TensorRT-LLM turns a standard model into a highly tuned hardware-specific serving engine.*

### 4.3 Data flow

Most of the speed comes from three things. Fused kernels cut memory traffic. Lower precision such as FP8 halves the bytes read per weight. In-flight batching keeps every slot of the batch doing useful work.

![TensorRT-LLM achieving high performance by compiling directly for a specific GPU architecture and applying aggressive hardware-specific kernel optimizations](../images/tensorrt-llm/1785874061316-746395154.png)

*This is exactly why TensorRT-LLM can outperform more general-purpose serving engines on NVIDIA hardware specifically.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A large model deployed on an NVIDIA GPU cluster gets compiled into a TensorRT-LLM optimized engine achieving maximum throughput and minimum latency resulting in cost-effective high-performance production serving.

![A large model deployed on an NVIDIA GPU cluster compiled into a TensorRT-LLM optimized engine maximum throughput and minimum latency achieved](../images/tensorrt-llm/1785874063443-209813122.png)

*This end-to-end view is exactly how TensorRT-LLM fits into squeezing maximum performance out of a dedicated NVIDIA hardware deployment.*

### 5.2 Component interaction

- The next lesson covers TGI which is Hugging Face's text generation serving engine.
- vLLM from the Open Source Model APIs module is the more vendor neutral alternative.
- Model export from the previous lesson produces the checkpoint TensorRT-LLM loads.

### 5.3 Scalability considerations

For models too large for one GPU TensorRT-LLM uses tensor parallelism inside a node and pipeline parallelism across nodes. NVIDIA Dynamo and Triton add routing and disaggregated serving where prefill and decode run on separate GPU pools.

### 5.4 Where it fits in production

TensorRT-LLM is used in production specifically by teams committed to NVIDIA hardware and needing maximum possible inference performance.

---

## 6. Examples

### 6.1 Beginner example

You do not need a GPU to see why in-flight batching matters. This simulation runs eight requests of different lengths through four batch slots. Each number is how many tokens a request still has to generate.

```python
requests = [12, 3, 8, 3, 15, 4, 6, 2]
slots = 4


def static_batching(lengths, slots):
    steps = 0
    for start in range(0, len(lengths), slots):
        batch = lengths[start:start + slots]
        steps += max(batch)
    return steps


def inflight_batching(lengths, slots):
    queue = list(lengths)
    running = []
    steps = 0
    while queue or running:
        while queue and len(running) < slots:
            running.append(queue.pop(0))
        running = [left - 1 for left in running]
        running = [left for left in running if left > 0]
        steps += 1
    return steps


total_tokens = sum(requests)
for name, fn in [("Static batching", static_batching), ("In-flight batching", inflight_batching)]:
    steps = fn(requests, slots)
    print(f"{name}: {steps} decode steps, GPU slot use {total_tokens / (steps * slots):.0%}")
```

Output:

```text
Static batching: 27 decode steps, GPU slot use 49%
In-flight batching: 18 decode steps, GPU slot use 74%
```

With static batching short requests finish early and their slots sit idle until the longest request in the batch is done. In-flight batching fills those slots immediately so the same work needs fewer steps.

### 6.2 Intermediate example

On a machine with an NVIDIA GPU and TensorRT-LLM installed you can start an OpenAI compatible server and call it with the normal OpenAI client.

```bash
trtllm-serve exports/support-bot-merged --host 0.0.0.0 --port 8000
```

```python
from openai import OpenAI

client = OpenAI(base_url="http://localhost:8000/v1", api_key="not-needed")
response = client.chat.completions.create(
    model="exports/support-bot-merged",
    messages=[{"role": "user", "content": "How do I reset my UPI PIN?"}],
    max_tokens=128,
)
print(response.choices[0].message.content)
```

Because the API matches OpenAI the rest of your application does not change when you swap engines.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team serving a fine-tuned 8B model benchmarks vLLM and TensorRT-LLM on the same H100 with their real prompt lengths. They quantise to FP8 and pick whichever engine gives better tokens per second at their latency target. They rebuild and re-benchmark on every model or GPU change.

---

## 7. Code Implementation

### 7.1 Complete implementation

This is the offline batch inference path with the current LLM API. It needs an NVIDIA GPU and the tensorrt_llm package so it is shown here and not run on a laptop.

```python
from tensorrt_llm import LLM, SamplingParams

llm = LLM(model="exports/support-bot-merged", tensor_parallel_size=1)
params = SamplingParams(max_tokens=128, temperature=0.2)

prompts = [
    "How do I reset my UPI PIN?",
    "My refund has not arrived after 7 days. What should I do?",
]
for output in llm.generate(prompts, params):
    print(output.prompt)
    print(output.outputs[0].text)
```

### 7.2 Code explanation

- LLM(model=...) loads a Hugging Face checkpoint folder or a Hub model ID and prepares the runtime.
- tensor_parallel_size splits the model across that many GPUs.
- SamplingParams controls generation such as max_tokens and temperature.
- llm.generate takes a list of prompts and batches them internally. Each result has the prompt and a list of outputs.

### 7.3 Best coding practices

- Pin the TensorRT-LLM version together with the CUDA driver and container image.
- If you use prebuilt engines rebuild them for each GPU architecture and TensorRT version.
- Check output quality after FP8 or INT4 quantisation and not only speed.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- TensorRT-LLM itself which is open source on GitHub under the Apache 2.0 licence.
- NVIDIA Triton Inference Server with its TensorRT-LLM backend for multi model production serving.
- NVIDIA TensorRT Model Optimizer for FP8 and INT4 quantisation before serving.

### 8.2 Frameworks

NVIDIA NIM containers and NVIDIA Dynamo use TensorRT-LLM as an inference backend.

### 8.3 Tools

trtllm-bench measures throughput and latency on your hardware. Nsight Systems shows where GPU time goes when you need deeper profiling.

### 8.4 When to use each

Use TensorRT-LLM specifically when deploying on NVIDIA hardware and maximum inference performance is the top priority.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Very high throughput and low latency on NVIDIA GPUs especially with FP8 or FP4.
- OpenAI compatible serving with trtllm-serve.
- Built in multi GPU and multi node parallelism.

### 9.2 Drawbacks

- Works only on NVIDIA GPUs.
- New model architectures can arrive later than in vLLM or plain transformers.
- Version coupling between drivers and CUDA and TensorRT-LLM makes upgrades heavier.

### 9.3 Trade-offs

TensorRT-LLM trades broad hardware flexibility for the maximum possible inference performance specifically on NVIDIA GPUs.

### 9.4 Common mistakes

- Copying an engine built for one GPU type onto another GPU type.
- Assuming it is always the fastest without benchmarking against vLLM or SGLang on your own traffic.
- Measuring only single request latency when production speed depends on batching many requests.

---

## 10. Best Practices

### 10.1 Industry standards

Teams that standardise on NVIDIA usually serve through Triton or NIM with TensorRT-LLM underneath and keep vLLM as a fallback for models TensorRT-LLM does not support yet.

### 10.2 Optimization techniques

Use FP8 on Hopper GPUs and NVFP4 on Blackwell when quality allows. Tune maximum batch size and maximum tokens in flight to fill the GPU without running out of KV cache memory.

### 10.3 Performance recommendations

Benchmark TensorRT-LLM against vLLM or other alternatives to confirm the performance benefit justifies its added specificity.

---

## 11. Real Company Usage

### 11.1 NVIDIA

NVIDIA develops TensorRT-LLM in the open and uses it inside its NIM inference microservices which package popular models with optimised engines.

### 11.2 Amazon

Amazon SageMaker's large model inference containers include a TensorRT-LLM option for serving LLMs on NVIDIA GPU instances.

### 11.3 Microsoft and Google

Both Azure and Google Cloud offer NVIDIA NIM and Triton based deployment on their GPU instances. That gives customers TensorRT-LLM without building it themselves.

### 11.4 General industry pattern

Many inference providers publish benchmarks comparing TensorRT-LLM with vLLM and SGLang. Results vary by model and batch size which is why serious teams always run their own tests.

### 11.5 Production architecture

A typical production pipeline committed to NVIDIA hardware uses TensorRT-LLM to achieve maximum inference performance for high-value workloads.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Extend the in-flight batching simulation. Add a fixed KV cache budget in tokens so a request can only join when enough cache is free. Measure how the step count changes as you shrink the budget.

### 12.2 Step-by-step implementation

1. Give each request a prompt length and an output length.
2. Track total KV cache tokens in use and only admit a request when it fits.
3. Compare static batching and in-flight batching at three cache budgets.
4. Write down how this explains the max batch size and max tokens settings in TensorRT-LLM.

### 12.3 Production-ready approach

A production-ready approach runs TensorRT-LLM in NVIDIA's official container behind Triton or trtllm-serve. It pins versions and benchmarks with trtllm-bench on real prompt lengths and checks quality after quantisation before rollout.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are out of memory errors at start up because the KV cache takes most free memory and version mismatch errors when an engine built with one TensorRT version is loaded by another. Wrong chat templates also cause poor answers that look like a model problem.

### 13.2 Debugging techniques

Start with a tiny model to confirm the install works. Then compare greedy outputs from TensorRT-LLM and plain transformers on a few prompts. If speed is poor check that batching is actually happening by sending many concurrent requests.

### 13.3 Monitoring

Monitor throughput and latency closely to confirm TensorRT-LLM is delivering its expected performance advantage in production.

### 13.4 Logging

Log the exact hardware target and TensorRT-LLM version used for every compiled engine.

### 13.5 Security

Ensure the TensorRT-LLM serving endpoint is properly secured especially in shared infrastructure environments.

### 13.6 Cost optimization

TensorRT-LLM's maximum performance can reduce the number of GPUs needed to handle a given inference workload lowering overall cost.

---

## 14. Summary

### 14.1 Key takeaways

- TensorRT-LLM is NVIDIA's open source library for fast LLM inference on NVIDIA GPUs.
- Its speed comes from fused kernels and low precision and in-flight batching with a paged KV cache.
- Current versions load Hugging Face checkpoints through an LLM API or trtllm-serve. Older engine builds are tied to one GPU type.

### 14.2 Important points to remember

- Rebuild engines when the GPU architecture or TensorRT version changes.
- Benchmark against vLLM or SGLang on your own traffic before committing.
- The next lesson covers TGI which is Hugging Face's text generation serving engine.

### 14.3 Quick revision

TensorRT-LLM runs LLMs on NVIDIA GPUs with optimised kernels and FP8 or INT4 and in-flight batching. It trades vendor flexibility for speed. The next lesson covers TGI.

