# vLLM

*AI Engineer › Prompting & APIs › Open Source Model APIs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/vllm

This lesson covers vLLM a popular open source inference engine built to serve a language model to many users at the same time on GPUs. It is the production counterpart to local tools like Ollama which are covered in their own lesson.

![Many simultaneous inference requests batched and scheduled efficiently by vLLM achieving high throughput and low latency serving](../images/vllm/1785873831674-30511226.png)

*This is exactly what vLLM does: it batches and schedules many simultaneous inference requests efficiently achieving high throughput and low latency serving.*

---

## 1. Introduction

### 1.1 What is it?

vLLM is an open source library and server for fast LLM inference. It started at UC Berkeley and is now hosted by the PyTorch Foundation. You give it a Hugging Face model name or a local folder. It loads the weights on one or more GPUs and serves an OpenAI compatible HTTP API. Its two core ideas are PagedAttention for KV cache memory and continuous batching for scheduling.

### 1.2 Why does it exist?

Naive serving wastes most of the GPU. A simple server either handles one request at a time or waits to fill a fixed batch and then waits again for the longest answer to finish. It also reserves KV cache memory for the maximum possible length of every request even though most answers are short. vLLM fixes both problems so one GPU can serve many more users at a similar latency.

### 1.3 Why should you learn it?

vLLM is one of the most widely used engines for self hosting open models such as Llama and Qwen and Mistral and Gemma. It also serves fine-tuned models and can serve many LoRA adapters on one base model. Because its API matches OpenAI's chat format an app can switch between a hosted API and your own vLLM server by changing the base URL.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A restaurant kitchen that prepares multiple orders simultaneously efficiently using its equipment and staff serves far more customers than one that handles each order completely before starting the next. vLLM serves inference requests the same way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team deploying a fine-tuned model to serve many simultaneous users needs a serving engine that maximizes GPU utilization that is exactly what vLLM is specifically designed to provide.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Exporting a model gives you weights on disk. Running a quick local test is easy with a desktop tool. Serving that model to hundreds of real users needs an engine that keeps the GPU busy and does not run out of memory. vLLM is one such engine and the ideas it made popular now appear in most serving systems.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| KV cache | The stored keys and values of earlier tokens that a model reuses when generating the next token |
| PagedAttention | Storing the KV cache in small fixed size blocks like virtual memory pages so memory is allocated only as tokens are produced |
| Continuous batching | Adding new requests to the running batch at every decoding step and removing finished ones immediately |
| Prefix caching | Reusing KV cache blocks for a shared prompt prefix such as a long system prompt across requests |
| Tensor parallelism | Splitting each layer of a large model across several GPUs with --tensor-parallel-size |
| Throughput | How many tokens or requests a server handles per second across all users |

### 3.2 Fundamental principles

Naive serving processes requests one at a time or in fixed batches. vLLM schedules at the level of single decoding steps. When one request finishes its slot is given to a waiting request on the very next step. PagedAttention makes this possible because a request's KV cache does not need one big contiguous chunk. It grows block by block and blocks are freed the moment the request ends.

![Naive serving processing requests one at a time compared with vLLM batching many requests and managing memory efficiently](../images/vllm/1785873834185-226363507.png)

*This comparison is exactly why vLLM achieves such dramatic throughput improvements over simpler serving approaches.*

### 3.3 Important components

- The scheduler which decides at every step which requests run and admits new ones when memory is free.
- The block manager which hands out KV cache blocks and shares them between requests that have the same prefix.
- The model runner which executes the forward pass with optimised attention kernels and CUDA graphs.
- The OpenAI compatible API server started with vllm serve which accepts chat and completion and embedding requests.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Multiple requests arrive simultaneously.
> - vLLM dynamically batches them together.
> - PagedAttention manages memory efficiently across requests.
> - Responses stream back quickly to each requester.

### 4.2 Internal processing

At start up vLLM loads the weights and then measures free GPU memory. It reserves a share set by --gpu-memory-utilization (0.9 by default) for the KV cache and splits it into blocks of 16 tokens. When requests arrive the scheduler runs a prefill step that processes each new prompt. It then runs decoding steps that produce one token for every running request at once.

If memory runs short vLLM pauses some requests and frees their blocks then resumes them later. With prefix caching a request that starts with the same long system prompt as an earlier one reuses those blocks and skips part of the prefill work. Tokens stream back to each client as soon as they are produced.

![Multiple requests arriving simultaneously vLLM dynamically batching them PagedAttention managing memory efficiently responses streamed back quickly](../images/vllm/1785873836094-33515956.png)

*This flow is exactly how vLLM achieves high throughput and low latency at the same time a combination naive serving struggles with.*

### 4.3 Data flow

A client sends a chat request to port 8000. The API server applies the model's chat template and tokenizes the prompt. The scheduler adds it to the next step. Generated tokens are detokenized and streamed back as OpenAI style chunks. Usage numbers for prompt and completion tokens come back at the end. Metrics such as running requests and KV cache use are exposed on a /metrics endpoint for Prometheus.

![Key vLLM innovations including PagedAttention managing memory like virtual memory pages and continuous batching letting new requests join mid-flight](../images/vllm/1785873837996-996395446.png)

*This is exactly the combination of techniques that made vLLM a breakthrough in efficient language model serving.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A fine-tuned model ready for deployment gets served using vLLM's optimized inference engine handling high request volume efficiently achieving cost-effective high-throughput production serving.

![A fine-tuned model served using vLLM's optimized inference engine handling high request volume efficiently cost-effective high-throughput serving](../images/vllm/1785873840734-738305246.png)

*This end-to-end view is exactly how vLLM fits into deploying a fine-tuned model for production high-volume inference.*

### 5.2 Component interaction

- Model export and adapter merging prepare the weights that vLLM loads. vLLM reads Hugging Face format folders directly and can also load LoRA adapters without merging.
- Ollama and llama.cpp are the local single user alternatives each covered in their own lesson.
- TGI and TensorRT-LLM are other production serving engines with similar goals.
- Batch inference uses vLLM's offline LLM class to process large prompt files at full GPU speed.

### 5.3 Scalability considerations

A single vLLM server scales with GPU memory because free KV cache blocks decide how many requests can run at once. Larger models are split over several GPUs with tensor parallelism. Beyond one machine teams run several vLLM replicas behind a load balancer or use Kubernetes based stacks built for vLLM. Shorter --max-model-len values and quantized weights such as AWQ or FP8 leave more memory for concurrent requests.

### 5.4 Where it fits in production

vLLM is widely used in production for self hosted open models when throughput and cost per token matter. Typical setups are an internal chat assistant on a company's own GPUs or a RAG backend that must keep data in India for compliance or a fine-tuned model that a hosted API cannot run.

---

## 6. Examples

### 6.1 Beginner example

Install vLLM on a Linux machine with an NVIDIA GPU and start the OpenAI compatible server. A 1.5 billion parameter model fits on a small cloud GPU.

```bash
pip install vllm

vllm serve Qwen/Qwen2.5-1.5B-Instruct \
  --max-model-len 4096 \
  --gpu-memory-utilization 0.90 \
  --api-key local-secret-key
```

Then call it with the normal OpenAI SDK. Only the base URL and key change.

```python
from openai import OpenAI

client = OpenAI(base_url="http://localhost:8000/v1", api_key="local-secret-key")

response = client.chat.completions.create(
    model="Qwen/Qwen2.5-1.5B-Instruct",
    messages=[{"role": "user", "content": "What is continuous batching?"}],
    max_tokens=150,
)
print(response.choices[0].message.content)
print(response.usage)

```

### 6.2 Intermediate example

For offline batch work skip the server and use the LLM class directly. vLLM batches all the prompts internally.

```python
from vllm import LLM, SamplingParams

llm = LLM(model="Qwen/Qwen2.5-1.5B-Instruct", gpu_memory_utilization=0.85, max_model_len=4096)
params = SamplingParams(temperature=0.7, top_p=0.9, max_tokens=128)

prompts = [
    [{"role": "user", "content": "Explain PagedAttention in two lines."}],
    [{"role": "user", "content": "Give three tips for a DSA interview."}],
    [{"role": "user", "content": "Write a haiku about Mumbai rain."}],
]

outputs = llm.chat(prompts, params)
for out in outputs:
    print(out.outputs[0].text.strip())
    print("---")

```

To serve several fine-tuned LoRA adapters on one base model start the server with LoRA enabled. Clients then pick an adapter by passing its name as the model.

```bash
vllm serve meta-llama/Llama-3.1-8B-Instruct \
  --enable-lora \
  --lora-modules brand-voice=./brand-voice-lora support-tone=./support-lora \
  --max-loras 2
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A production team switches from a naive serving setup to vLLM significantly increasing their throughput and reducing serving costs for the same GPU hardware.

---

## 7. Code Implementation

### 7.1 Complete implementation

vLLM needs a GPU so the script below simulates its two key ideas instead. It runs twelve requests through four batch slots with static batching and with continuous batching. It also compares KV cache space reserved per request with paged blocks against reserving the full 2048 token maximum.

```python
import math
from collections import deque

output_lengths = [20, 300, 40, 35, 280, 25, 30, 310, 45, 22, 260, 38]
SLOTS = 4


def static_batching(lengths: list[int], slots: int) -> int:
    steps = 0
    for i in range(0, len(lengths), slots):
        steps += max(lengths[i:i + slots])
    return steps


def continuous_batching(lengths: list[int], slots: int) -> int:
    waiting = deque(lengths)
    running: list[int] = []
    steps = 0
    while waiting or running:
        while waiting and len(running) < slots:
            running.append(waiting.popleft())
        steps += 1
        running = [left - 1 for left in running if left > 1]
    return steps


useful = sum(output_lengths)
for name, fn in [("static", static_batching), ("continuous", continuous_batching)]:
    steps = fn(output_lengths, SLOTS)
    print(f"{name:10} decode steps={steps:4}  slot utilisation={useful / (steps * SLOTS):.0%}")

BLOCK = 16
MAX_LEN = 2048
contiguous = len(output_lengths) * MAX_LEN
paged = sum(math.ceil(n / BLOCK) * BLOCK for n in output_lengths)
print(f"KV slots reserved: contiguous={contiguous}  paged={paged}  ({paged / contiguous:.1%} of contiguous)")

```

### 7.2 Code explanation

Running it prints:

```text
static     decode steps= 870  slot utilisation=40%
continuous decode steps= 397  slot utilisation=88%
KV slots reserved: contiguous=24576  paged=1504  (6.1% of contiguous)
```

- static_batching runs each group of four until its longest request ends. Short requests sit idle in their slots while one long answer finishes.
- continuous_batching refills a slot on the very next step after a request finishes. The same work takes 397 steps instead of 870.
- Slot utilisation rises from 40 percent to 88 percent which is the source of vLLM's throughput gains.
- Paged blocks of 16 tokens reserve only about 6 percent of the memory that full length contiguous reservation would need. That freed memory lets more requests run together.

### 7.3 Best coding practices

- Use vllm serve or the official Docker image instead of writing your own serving loop.
- Set --max-model-len to what your app really needs. A smaller value leaves more KV cache for concurrent users.
- Always set --api-key or put the server behind an authenticated gateway.
- Load test with realistic prompt and output lengths before choosing GPU size.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- vLLM itself with the vllm serve command and the LLM Python class.
- Hugging Face Transformers format models which vLLM loads directly from the Hub or a local folder.
- The OpenAI SDK as the client for the vLLM server.

### 8.2 Frameworks

Ray Serve has an LLM serving layer built on vLLM. Kubernetes projects such as the vLLM production stack and llm-d add routing and autoscaling across many vLLM replicas.

### 8.3 Tools

vLLM ships a benchmarking script for throughput and latency. Prometheus and Grafana read its /metrics endpoint to track running and waiting requests and KV cache usage and time to first token.

### 8.4 When to use each

Use vLLM when you self host a model for many concurrent users on NVIDIA or AMD GPUs. Use Ollama or llama.cpp for a laptop or a single user. Use a hosted API when you do not want to manage GPUs at all.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- vLLM achieves dramatically higher throughput than naive serving approaches.
- Its efficient memory management enables serving larger models or more concurrent requests on the same hardware.

### 9.2 Drawbacks

- vLLM needs a supported GPU for good performance and adds setup and tuning work.
- New model architectures sometimes need a newer vLLM release before they are supported.
- Start up takes time because weights are loaded and kernels are prepared before the first request.

### 9.3 Trade-offs

vLLM trades some setup complexity for dramatically improved throughput and cost efficiency at production scale.

### 9.4 Common mistakes

- Using naive unbatched serving for high volume traffic when vLLM would give large gains.
- Leaving --max-model-len at the model maximum and running out of KV cache with few users.
- Running another process on the same GPU without lowering --gpu-memory-utilization.
- Exposing the server without an API key.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice uses vLLM or a similar high-throughput serving engine as the default choice for production-scale language model deployment.

### 10.2 Optimization techniques

Tune --max-num-seqs and --max-model-len and --gpu-memory-utilization with real load tests. Use quantized weights to fit a bigger model or more users. Keep long shared system prompts identical across requests so prefix caching can reuse them.

### 10.3 Performance recommendations

Track time to first token and inter token latency as well as throughput. Higher batch sizes raise throughput but can slow each user. Pick the setting that meets your latency target at peak load.

---

## 11. Real Company Usage

### 11.1 Google

Google Cloud's Vertex AI Model Garden offers vLLM based serving containers for deploying open models.

### 11.2 Amazon

AWS offers vLLM as a backend in its SageMaker large model inference containers.

### 11.3 Meta

New Meta Llama releases have typically had vLLM support on launch day so developers can self host them right away.

### 11.4 Red Hat

Red Hat AI Inference Server is a supported enterprise distribution built on vLLM.

### 11.5 Anyscale

Anyscale's Ray Serve LLM library uses vLLM as its inference engine.

### 11.6 Hugging Face

Hugging Face Inference Endpoints lets users pick vLLM as the serving engine for a deployed model.

### 11.7 Production architecture

A typical production setup runs several vLLM replicas on GPU nodes behind an authenticated gateway. It uses prefix aware routing for shared prompts and Prometheus dashboards for KV cache use and latency.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Run the batching simulation from section 7 with your own request lengths. If you have access to a GPU machine also serve a small model with vLLM and load test it.

### 12.2 Step-by-step implementation

1. Change output_lengths and SLOTS in the simulation and watch how utilisation changes.
2. Start vllm serve with a small instruct model and an API key.
3. Send 50 concurrent requests from a Python script using the OpenAI SDK with threads or asyncio.
4. Record requests per second and time to first token and repeat with a lower --max-model-len.
5. Consider how this relates to the GPU cost per thousand requests.

### 12.3 Production-ready approach

A production ready approach uses the official image and pins the vLLM version. It sets memory and length limits from load tests and secures the endpoint. It monitors /metrics and scales replicas with traffic.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is an out of memory error at start up because --max-model-len is too large for the KV cache that remains. Another is requests queueing for a long time because too few KV cache blocks are free for the traffic.

### 13.2 Debugging techniques

Read the start up log which reports how many KV cache blocks were allocated and the maximum concurrency. Lower --max-model-len or raise --gpu-memory-utilization or use a quantized model if the numbers are too small.

### 13.3 Monitoring

Monitor throughput latency and GPU utilization continuously to confirm vLLM is performing as expected under real traffic.

### 13.4 Logging

Log vLLM's configuration and version for every production deployment for reproducibility and troubleshooting.

### 13.5 Security

vLLM does not require a key by default. Use --api-key or an authenticated gateway. Only load models from trusted sources and avoid trust_remote_code unless you have reviewed the model's code. Keep each tenant's data separate in multi tenant deployments.

### 13.6 Cost optimization

Higher GPU utilisation means fewer GPUs for the same traffic. Serving many LoRA adapters on one base model instead of one deployment per fine-tuned model saves a lot of GPU memory and money.

---

## 14. Summary

### 14.1 Key takeaways

- vLLM is a high throughput inference engine built on PagedAttention and continuous batching.
- It serves an OpenAI compatible API with vllm serve and offers an LLM class for offline batches.
- Key settings are --gpu-memory-utilization and --max-model-len and --tensor-parallel-size.
- It is one of the most widely used engines for self hosted production serving.

### 14.2 Important points to remember

- Tune memory and length settings for your hardware and workload.
- Secure the endpoint with an API key or gateway.
- Use Ollama or llama.cpp for local single user work and vLLM for many concurrent users.

### 14.3 Quick revision

vLLM keeps GPUs busy with continuous batching and avoids KV cache waste with PagedAttention. Start it with vllm serve and call it with the OpenAI SDK. Tune memory settings with real load tests and secure the endpoint.

