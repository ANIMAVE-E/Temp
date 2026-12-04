# GPU Deployment

*AI Engineer › Deployment & LLMOps › Deployment* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deployment-llmops/gpu-deployment

Serverless Deployment covered in the previous lesson suits small models with light or bursty traffic. This lesson covers GPU Deployment which is how you run large models such as LLMs and embedding models and vision models on machines with NVIDIA GPUs. You will learn how to size GPU memory and how to serve a model so the expensive GPU stays busy.

![A large model needing heavy parallel compute GPU Deployment running it on specialized hardware built for that workload inference that would be impractically slow on a CPU alone speeds up](../images/gpu-deployment/1785947476998-832376836.png)

*This is exactly what GPU Deployment provides: the specialized hardware a large model actually needs to run fast enough for real use.*

---

## 1. Introduction

### 1.1 What is it?

GPU Deployment means running model inference on a machine with one or more GPUs attached. The model weights are loaded into GPU memory which is called VRAM and every request is computed on the GPU. In practice this is a GPU virtual machine on a cloud or a Kubernetes node pool with GPUs or a managed endpoint that gives you a GPU behind an API.

Deployment here is more than running model.to("cuda"). It includes picking a GPU with enough memory and choosing a serving engine that batches requests and packaging drivers and CUDA libraries in the container and watching memory and utilisation in production.

### 1.2 Why does it exist?

Neural network inference is mostly large matrix multiplications. A CPU has a few dozen powerful cores. A data centre GPU has thousands of simpler cores plus memory bandwidth measured in terabytes per second. For a 7 billion parameter LLM every generated token needs the full set of weights read from memory once so bandwidth decides speed. On a CPU such a model may produce a handful of tokens per second. On a suitable GPU with a good serving engine it can produce dozens of tokens per second for each of many users at once.

### 1.3 Why should you learn it?

GPUs are usually the largest line in an AI team's cloud bill. An engineer who can estimate memory needs and pick the smallest GPU that works and keep it fully used saves real money. These skills also prepare you for the Inference Optimization module later in this course which covers Quantization and Batching and Model Parallelism in depth.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A dhaba kitchen with one cook makes one roti at a time. A wedding caterer has a long tawa and ten cooks making a hundred rotis together. The caterer is wasted on a family dinner but nothing else can feed a thousand guests on time. A GPU is the caterer. It shines when there is a lot of parallel work and it is expensive when it sits idle.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A Hyderabad edtech team self hosted an 8B parameter LLM for doubt solving. On a 32 core CPU machine one answer of 200 tokens took close to a minute. They moved to a single 24 GB GPU running vLLM. The same answer streamed in a few seconds and the GPU served about twenty students at once because the engine batched their requests. The GPU machine cost more per hour but far less per answer.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Serverless and CPU deployments work for small models. Once a model has billions of parameters or must answer in real time the only practical options are GPUs that you run or a hosted API that runs GPUs for you. GPU deployment is the skill behind the first option.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| VRAM | Memory on the GPU. Weights and the KV cache and activations must all fit here |
| CUDA | NVIDIA's platform and libraries that let PyTorch and other frameworks run code on NVIDIA GPUs |
| Precision | How many bytes store each weight. FP32 uses 4 and FP16 or BF16 use 2 and INT8 uses 1 and INT4 uses half a byte |
| KV cache | Stored attention keys and values for tokens already processed so an LLM does not recompute them for every new token |
| Continuous batching | A serving technique that adds and removes requests from the running batch at every generation step to keep the GPU busy |
| Tensor parallelism | Splitting each layer of a model across several GPUs when it does not fit on one |
| GPU utilisation | The share of time the GPU was running work. A high value does not prove the GPU is used efficiently |

### 3.2 Fundamental principles

Two numbers decide whether a model fits on a GPU. The first is weight memory which is roughly parameters multiplied by bytes per parameter. An 8B model in BF16 needs about 16 GB just for weights. The second is the KV cache which grows with every token of every active request. Whatever VRAM is left after the weights decides how many users and how much context you can serve at once.

Speed follows a similar rule. Reading the prompt is compute heavy and parallel. Generating tokens one by one is limited by memory bandwidth. Batching many users together lets the GPU read the weights once and use them for all of them which is why serving engines matter so much.

![CPU deployment being general-purpose and fine for small models or light traffic compared with GPU deployment using specialized parallel hardware built for large model workloads](../images/gpu-deployment/1785947479097-371064369.png)

*This comparison shows exactly when a model workload justifies the added cost and complexity of GPU deployment.*

### 3.3 Important components

- The GPU hardware such as NVIDIA T4 with 16 GB or L4 with 24 GB or A100 with 40 or 80 GB or H100 with 80 GB.
- The NVIDIA driver on the host and the NVIDIA Container Toolkit so containers can see the GPU.
- CUDA enabled libraries inside the image such as a CUDA build of PyTorch.
- A serving engine such as vLLM or SGLang or NVIDIA Triton Inference Server with TensorRT-LLM.
- Scheduling in Kubernetes through the NVIDIA device plugin so a pod can request nvidia.com/gpu.
- GPU monitoring through nvidia-smi or the DCGM exporter for Prometheus.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Estimate VRAM for weights plus KV cache at your target context length and concurrency.
> - Choose the smallest GPU type that fits with headroom or plan for quantization or several GPUs.
> - Build a container image with a CUDA enabled serving engine and pin its version.
> - Deploy it on a GPU node and load the weights once at start-up.
> - Send requests through the engine which batches them on the GPU.
> - Watch latency and throughput and memory and adjust batch limits or GPU type.

### 4.2 Internal processing

At start-up the engine copies weights from disk or object storage into VRAM and then reserves most of the remaining VRAM for the KV cache. vLLM for example uses the gpu-memory-utilization setting to decide this share. When requests arrive the engine runs a prefill step for each new prompt and then decode steps that produce one token per active request per step. Finished requests leave the batch and waiting ones join without waiting for the whole batch to finish. This is continuous batching.

![A large model selected for deployment infrastructure with an attached GPU provisioned for it the model running its heavy computation across the GPU's parallel cores predictions returning much faster than an equivalent CPU-only setup](../images/gpu-deployment/1785947480917-847614804.png)

*This flow is exactly the practical process behind why GPU deployment delivers meaningfully faster inference for large models.*

### 4.3 Data flow

A request carries text from the client to the API server on the CPU side. The server tokenizes it and hands token IDs to the GPU. Weights and KV cache never leave the GPU. Only the generated token IDs come back to the CPU where they are turned into text and streamed to the client. Moving data between CPU and GPU is slow compared with work on the GPU so good servers keep that traffic small.

![Why GPU Deployment matters for heavy model workloads including handling the heavy parallel computation large models actually need meaningfully reducing inference latency for large models and making real-time use of large models practical at all](../images/gpu-deployment/1785947483157-119939398.png)

*Recognizing these benefits together is exactly why GPU deployment is standard for large latency-sensitive models.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Clients call a gateway that handles authentication and rate limits. The gateway forwards requests to one or more GPU pods running a serving engine. Each pod holds a full copy of the model in VRAM or a slice of it when tensor parallelism is used. A metrics exporter on each node reports GPU memory and utilisation and an autoscaler adds GPU pods based on queue length or latency rather than CPU usage.

![An application needing fast inference from a large model requests sent to a deployment backed by GPU hardware the GPU running the model's heavy computation in parallel fast predictions returned at a speed a CPU-only setup could not match](../images/gpu-deployment/1785947484911-548109924.png)

*This end-to-end view is exactly how GPU deployment makes fast real-time inference from a large model actually practical.*

### 5.2 Component interaction

- This builds on Kubernetes from earlier in this module which schedules GPU pods using the nvidia.com/gpu resource.
- It contrasts with Serverless Deployment from the previous lesson. Serverless GPU platforms exist but large LLMs often load too slowly for scale to zero.
- The next lesson covers CI/CD for LLMs which automates testing and shipping these deployments.
- Quantization and Batching and Model Parallelism in the Inference Optimization module go deeper into making GPU serving cheaper and faster.

### 5.3 Scalability considerations

Scale up first by using a larger GPU or more GPUs per pod when the model does not fit. Scale out by adding replicas when one copy cannot handle the traffic. GPU instances take minutes to provision and large models take time to load so autoscaling must react early. Teams often keep a minimum number of warm replicas and scale on queue depth or time to first token.

### 5.4 Where it fits in production

Use GPU deployment for self hosted LLMs and embedding models at high volume and image or speech models. Many teams start with a hosted LLM API and move to their own GPUs when privacy rules or cost at scale or the need for a fine tuned open model justify the operational work.

---

## 6. Examples

### 6.1 Beginner example

Before renting a GPU estimate whether the weights fit. This script multiplies parameters by bytes per parameter and adds 20 percent headroom for the CUDA context and activations. It then picks the first GPU that is large enough.

```python
BYTES_PER_PARAM = {"fp32": 4, "fp16/bf16": 2, "int8": 1, "int4": 0.5}
GPUS = {"T4": 16, "L4": 24, "A100 40GB": 40, "A100 80GB": 80, "H100": 80}


def weights_gb(params_billion, precision):
    return params_billion * BYTES_PER_PARAM[precision]


for name, params in [("7B", 7), ("8B", 8), ("70B", 70)]:
    for precision in ["fp16/bf16", "int4"]:
        need = weights_gb(params, precision) * 1.2
        fits = [gpu for gpu, gb in GPUS.items() if gb >= need]
        print(f"{name} {precision:<9} needs ~{need:5.1f} GB -> {fits[0] if fits else 'needs several GPUs'}")
```

Output:

```text
7B fp16/bf16 needs ~ 16.8 GB -> L4
7B int4      needs ~  4.2 GB -> T4
8B fp16/bf16 needs ~ 19.2 GB -> L4
8B int4      needs ~  4.8 GB -> T4
70B fp16/bf16 needs ~168.0 GB -> needs several GPUs
70B int4      needs ~ 42.0 GB -> A100 80GB

```

This only covers weights. The intermediate example shows why the KV cache changes the answer.

### 6.2 Intermediate example

For an LLM the KV cache decides how many requests fit at once. The cache per token is 2 for keys and values times layers times KV heads times head dimension times bytes per value. The numbers below match Llama 3.1 8B which has 32 layers and 8 KV heads of dimension 128.

```python
def kv_cache_bytes_per_token(layers, kv_heads, head_dim, bytes_per_value=2):
    return 2 * layers * kv_heads * head_dim * bytes_per_value


per_token = kv_cache_bytes_per_token(layers=32, kv_heads=8, head_dim=128)
print(f"KV cache per token: {per_token / 1024:.0f} KiB")

gpu_gb = 24
weights_gb = 16
usable_gb = gpu_gb * 0.90 - weights_gb
tokens_that_fit = int(usable_gb * 1024**3 / per_token)
print(f"Free for KV cache on a {gpu_gb} GB GPU: {usable_gb:.1f} GB")
print(f"Tokens that fit: {tokens_that_fit:,}")
for context in [2048, 4096, 8192]:
    print(f"  {context}-token requests at once: {tokens_that_fit // context}")
```

Output:

```text
KV cache per token: 128 KiB
Free for KV cache on a 24 GB GPU: 5.6 GB
Tokens that fit: 45,875
  2048-token requests at once: 22
  4096-token requests at once: 11
  8192-token requests at once: 5

```

The model fits on a 24 GB L4 but only five full 8K context requests fit at once. If you need more concurrency you can quantize the weights or use a GPU with more memory or limit the maximum context length.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A legal tech company serves a fine tuned 8B model with vLLM on Kubernetes. Each pod gets one L4 GPU and a maximum context of 8,192 tokens. The deployment keeps two replicas always running and an autoscaler adds pods when waiting requests pass a threshold. Embeddings for search run on a separate cheaper T4 pool because they need far less memory.

---

## 7. Code Implementation

### 7.1 Complete implementation

For your own PyTorch models the core pattern is the same everywhere. Pick the device and use half precision on the GPU and run inference without gradients and measure time correctly. GPU calls are asynchronous so you must call torch.cuda.synchronize before reading the clock.

```python
import time

import torch


def pick_device():
    if torch.cuda.is_available():
        return torch.device("cuda"), torch.float16
    return torch.device("cpu"), torch.float32


def build_model(device, dtype):
    model = torch.nn.Sequential(
        torch.nn.Linear(512, 1024),
        torch.nn.ReLU(),
        torch.nn.Linear(1024, 2),
    )
    return model.to(device=device, dtype=dtype).eval()


@torch.inference_mode()
def predict(model, batch, device, dtype):
    batch = batch.to(device=device, dtype=dtype, non_blocking=True)
    logits = model(batch)
    return logits.float().softmax(dim=-1).cpu()


def timed(model, batch, device, dtype, runs=20):
    predict(model, batch, device, dtype)
    if device.type == "cuda":
        torch.cuda.synchronize()
    start = time.perf_counter()
    for _ in range(runs):
        predict(model, batch, device, dtype)
    if device.type == "cuda":
        torch.cuda.synchronize()
    return (time.perf_counter() - start) / runs * 1000


if __name__ == "__main__":
    torch.manual_seed(0)
    device, dtype = pick_device()
    model = build_model(device, dtype)
    batch = torch.randn(8, 512)
    probs = predict(model, batch, device, dtype)
    print("device:", device.type, "dtype:", dtype)
    print("output shape:", tuple(probs.shape), "rows sum to 1:", torch.allclose(probs.sum(dim=1), torch.ones(8)))
    ms = timed(model, batch, device, dtype)
    print("timing measured:", ms > 0)
    if device.type == "cuda":
        print(f"GPU memory allocated: {torch.cuda.memory_allocated() / 1024**2:.1f} MiB")
```

Output on a machine without an NVIDIA GPU:

```text
device: cpu dtype: torch.float32
output shape: (8, 2) rows sum to 1: True
timing measured: True

```

On a GPU machine the first line shows cuda and torch.float16 and a memory line is added. For LLMs you normally do not write this loop yourself. You run a serving engine such as vLLM which exposes an OpenAI compatible API.

```bash
vllm serve meta-llama/Llama-3.1-8B-Instruct --max-model-len 8192 --gpu-memory-utilization 0.90 --port 8000

```

```python
from openai import OpenAI

client = OpenAI(base_url="http://localhost:8000/v1", api_key="not-needed-locally")

response = client.chat.completions.create(
    model="meta-llama/Llama-3.1-8B-Instruct",
    messages=[{"role": "user", "content": "Explain GPU memory in one line."}],
    max_tokens=60,
)
print(response.choices[0].message.content)
```

On Kubernetes the pod asks for a GPU in its resource limits and the NVIDIA device plugin places it on a GPU node.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: llm-server
spec:
  replicas: 2
  selector:
    matchLabels:
      app: llm-server
  template:
    metadata:
      labels:
        app: llm-server
    spec:
      containers:
        - name: vllm
          image: vllm/vllm-openai:PINNED_VERSION
          args: ["--model", "meta-llama/Llama-3.1-8B-Instruct", "--max-model-len", "8192"]
          ports:
            - containerPort: 8000
          resources:
            limits:
              nvidia.com/gpu: 1
          readinessProbe:
            httpGet:
              path: /health
              port: 8000
            initialDelaySeconds: 60

```

### 7.2 Code explanation

- pick_device chooses CUDA with FP16 when a GPU exists and falls back to CPU with FP32 so the same code runs in tests.
- Calling model.to with the chosen device and dtype moves the weights once at start-up. Inputs move on every call and must use the same device and dtype.
- torch.inference_mode turns off gradient tracking which saves memory and time during serving.
- The timing helper runs one warm-up call and synchronises the GPU before and after the timed loop. Without that you measure only how fast work was queued.
- vllm serve starts an OpenAI compatible server. max-model-len caps context per request and gpu-memory-utilization sets how much VRAM the engine may use.
- The OpenAI client points base_url at your own server so application code stays the same whether the model is hosted or self served.
- Replace PINNED_VERSION with a tested release tag. Never use latest for a GPU image because CUDA and driver compatibility can change.

### 7.3 Best coding practices

- Load weights once at start-up and keep the model in eval mode.
- Keep inputs and model on the same device and dtype to avoid device mismatch errors.
- Batch requests instead of running one at a time.
- Use a long enough readiness probe delay because large models take a while to load.
- Pin the serving engine and CUDA versions and test upgrades on a staging GPU first.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch with CUDA for custom model servers.
- vLLM which provides PagedAttention and continuous batching and an OpenAI compatible server.
- SGLang which is another high throughput LLM serving engine.
- NVIDIA Triton Inference Server and TensorRT-LLM for optimised serving on NVIDIA hardware.
- Hugging Face Transformers for loading models with a device_map and for quick prototypes.

### 8.2 Frameworks

On Kubernetes the NVIDIA GPU Operator installs drivers and the device plugin and the DCGM exporter. KServe and Ray Serve add model serving features on top. Managed options include Amazon SageMaker endpoints and Google Vertex AI endpoints and Azure Machine Learning online endpoints which all offer GPU instance types.

### 8.3 Tools

nvidia-smi shows memory and utilisation on a machine. The DCGM exporter sends GPU metrics to Prometheus for Grafana dashboards. NVIDIA Nsight Systems profiles where time goes inside a request. vLLM and other engines also expose their own metrics such as running and waiting requests and time to first token.

### 8.4 When to use each

| Need | Good starting choice |
|---|---|
| Small classical or small transformer model | CPU deployment |
| Embedding model or 7B to 8B LLM | One 24 GB GPU such as L4 or A10G with a serving engine |
| Large LLM in the 70B range | Several 80 GB GPUs with tensor parallelism or a quantized model |
| Occasional GPU work | Serverless GPU platform from the previous lesson |
| Strict privacy or on premises rules | Self hosted GPUs in your own data centre or private cloud |

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Makes large models fast enough for real time use.
- Batching lets one GPU serve many users so cost per request can be low at high traffic.
- Self hosting gives control over data and model choice and fine tuned weights.

### 9.2 Drawbacks

- GPU instances cost many times more per hour than CPU instances and they cost the same when idle.
- Popular GPU types can be hard to get in some regions.
- Drivers and CUDA versions and serving engines add operational work.
- Large models load slowly which makes fast scaling hard.

### 9.3 Trade-offs

GPU deployment trades higher fixed cost and complexity for speed and control. At low traffic a hosted API or a serverless GPU is usually cheaper. At high steady traffic a well batched self hosted GPU can be cheaper per token. Quantization trades a small amount of quality for lower memory and cost.

### 9.4 Common mistakes

- Sizing the GPU for weights only and running out of memory once real context lengths and concurrency arrive.
- Serving an LLM with a plain for loop around model.generate so the GPU handles one request at a time.
- Reading GPU time without synchronising and reporting impossibly fast latencies.
- Putting a small model on an expensive GPU it barely uses.
- Autoscaling GPU pods on CPU usage which says little about GPU load.

---

## 10. Best Practices

### 10.1 Industry standards

Teams typically serve LLMs with a dedicated engine such as vLLM or SGLang or TensorRT-LLM behind an OpenAI compatible API. They pin image versions and run GPU pods in their own node pools with taints so other workloads do not land there.

### 10.2 Optimization techniques

Use BF16 or FP16 instead of FP32. Consider INT8 or INT4 quantization when the quality loss is acceptable. Cap maximum context length to what your product needs. Turn on prefix caching when many requests share a long system prompt. These ideas are covered properly in the Inference Optimization module.

### 10.3 Performance recommendations

Measure time to first token and tokens per second per user and total throughput under realistic load. Tune the maximum number of concurrent sequences until latency targets are just met. That is usually the point of best cost per request.

---

## 11. Real Company Usage

### 11.1 vLLM

vLLM is an open source LLM serving engine that started at UC Berkeley. Its PagedAttention design for the KV cache and its continuous batching are now standard ideas in LLM serving.

### 11.2 NVIDIA

NVIDIA publishes the GPU Operator and device plugin for Kubernetes and Triton Inference Server and TensorRT-LLM. Most self hosted LLM deployments run on this software stack.

### 11.3 Hugging Face

Hugging Face Inference Endpoints let you deploy a Hub model on a chosen GPU type such as T4 or L4 or A100 which shows the same sizing decisions from this lesson as a product.

### 11.4 Amazon SageMaker

SageMaker real time endpoints offer GPU instance families and AWS documents large model inference containers for serving LLMs on them.

### 11.5 Google Cloud

Google Kubernetes Engine supports GPU node pools and Google documents serving open LLMs on GKE with vLLM. Cloud Run can also attach GPUs to serverless containers.

### 11.6 OpenAI

OpenAI has written publicly about scaling Kubernetes to thousands of nodes for its GPU workloads which shows how central GPU scheduling is at large scale.

### 11.7 Production architecture

A typical setup has a gateway in front of a Kubernetes GPU node pool running a serving engine. Weights come from a model registry or object storage and are cached on node disks. Prometheus scrapes GPU and engine metrics and an autoscaler adds replicas on queue depth. Small models and embeddings run on cheaper GPUs or CPUs separately.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Serve a small open LLM such as a 1B to 3B instruct model on one cloud GPU or a free notebook GPU. Measure how memory and latency change as you add concurrent users.

### 12.2 Step-by-step implementation

1. Use the script in 6.1 and 6.2 to estimate weights and KV cache for your chosen model.
2. Start a GPU machine and confirm the GPU with nvidia-smi.
3. Run vllm serve with a maximum context length that fits your estimate.
4. Call it with the OpenAI client from section 7.1.
5. Send 1 and then 5 and then 20 concurrent requests with a load tool and record time to first token and total throughput.
6. Write down which GPU type and settings give the lowest cost per 1,000 answers for your target latency.

### 12.3 Production-ready approach

A production ready version pins the engine image and runs at least two replicas and sets a readiness probe that waits for model loading. It exports GPU and engine metrics and alerts on out of memory restarts and queue growth. It is tested with realistic prompt lengths before launch.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

CUDA out of memory errors come from long prompts or too many concurrent requests. Device mismatch errors happen when the model is on the GPU but an input tensor is still on the CPU. A container that cannot see the GPU usually means the host driver or the NVIDIA Container Toolkit is missing or the pod did not request nvidia.com/gpu.

### 13.2 Debugging techniques

Run nvidia-smi inside the container to confirm the GPU is visible. Print torch.cuda.is_available and the device of the model and the inputs. For memory problems log prompt lengths and concurrent requests at the moment of failure and reduce maximum context or batch size to confirm the cause.

### 13.3 Monitoring

Track VRAM used and GPU utilisation and engine queue length and time to first token and tokens per second. GPU utilisation alone can look high while the GPU is poorly used so pair it with throughput numbers.

### 13.4 Logging

Log the model and engine version and the GPU type for each pod. Per request log prompt tokens and output tokens and latency so you can connect slow requests to long inputs.

### 13.5 Security

Keep model weights and Hugging Face tokens in a secrets store and never in the image. Expose the serving engine only inside the cluster and put authentication at the gateway because GPU time is expensive to abuse.

### 13.6 Cost optimization

Choose the smallest GPU that meets your memory and latency needs. Keep batches full during busy hours and scale replicas down at night. Use spot or preemptible GPUs for batch jobs that can restart. Compare your cost per million tokens with hosted API prices regularly.

---

## 14. Summary

### 14.1 Key takeaways

- GPUs make large model inference fast because of massive parallelism and memory bandwidth.
- VRAM must hold the weights plus the KV cache. Estimate both before choosing a GPU.
- Serving engines with continuous batching let one GPU serve many users.
- GPUs are expensive so right sizing and high utilisation matter.

### 14.2 Important points to remember

- Weights in BF16 need about 2 bytes per parameter so an 8B model needs about 16 GB.
- Synchronise before timing GPU work.
- Pin CUDA and engine versions and never deploy the latest tag.
- The next lesson covers CI/CD for LLMs which automates testing and releasing model changes.

### 14.3 Quick revision

GPU Deployment runs models on GPU machines so large models answer quickly. Size VRAM for weights and KV cache and use a serving engine that batches requests and monitor memory and throughput. The next lesson covers CI/CD for LLMs which automates testing and releasing model changes.

