# TGI

*AI Engineer › Fine-Tuning › Inference & Serving* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/tgi

The previous lesson covered TensorRT-LLM which squeezes maximum speed out of NVIDIA GPUs. This lesson covers TGI (Text Generation Inference). It is Hugging Face's open source server for running LLMs behind an HTTP API and it powered Hugging Face's own hosted inference for years.

![A Hugging Face model checkpoint served by TGI with built-in optimizations providing a production-ready text generation API](../images/tgi/1785874169473-495803781.png)

*This is exactly what TGI does: it serves a Hugging Face model checkpoint with built-in optimizations providing a production-ready text generation API quickly.*

---

## 1. Introduction

### 1.1 What is it?

TGI is a production inference server written in Rust and Python. You point it at a model ID on the Hugging Face Hub or a local folder and it starts an HTTP server. The server exposes a native /generate route and an OpenAI compatible /v1/chat/completions route plus /health and Prometheus /metrics.

Under the hood it uses continuous batching and paged attention with Flash Attention kernels. It can shard a model across several GPUs with tensor parallelism and load quantised weights such as GPTQ and AWQ or quantise on the fly with bitsandbytes or FP8. It can also serve several LoRA adapters on one base model.

### 1.2 Why does it exist?

A plain transformers generate loop handles one request at a time and wastes most of the GPU. Hugging Face needed a server that could batch many users together and stream tokens and survive production traffic for its Inference Endpoints and HuggingChat. TGI was built for that and then released as open source.

### 1.3 Why should you learn it?

TGI is still found in many existing deployments. Amazon SageMaker's Hugging Face LLM containers and Google Cloud's Hugging Face containers are built on it. Its flags such as max input tokens and max total tokens map directly to the memory trade-offs every LLM server has to make.

Note the status of the project. In late 2025 Hugging Face moved TGI into maintenance mode. It still receives bug fixes but new features now land mainly in engines such as vLLM and SGLang. For a brand new deployment compare those options first and check the TGI README for the latest guidance.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Using accessories designed specifically by the same manufacturer as your device often provides smoother integration than mixing brands. TGI provides this same kind of smooth native integration for Hugging Face models.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team fine-tuned a Llama model with Transformers and PEFT and merged the adapter. They need an HTTP API with streaming and health checks and metrics for their Kubernetes cluster this week. TGI gives them that with one Docker command.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> TensorRT-LLM from the previous lesson needs NVIDIA specific tooling. vLLM is an independent project. TGI comes from the same team as Transformers PEFT and TRL so it reads the same checkpoint folders and chat templates you already produce.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| TGI | Text Generation Inference. Hugging Face's open source LLM server |
| Router and shards | A Rust router accepts HTTP requests and schedules batches. Python model shards run the model on one GPU each |
| Continuous batching | New requests join the running batch at every step instead of waiting for the batch to finish |
| max-input-tokens | The longest prompt the server will accept |
| max-total-tokens | Prompt plus generated tokens allowed for one request. This drives KV cache memory per request |
| Messages API | The OpenAI compatible /v1/chat/completions route that applies the model's chat template |

### 3.2 Fundamental principles

vLLM is an independent project focused on throughput and broad model support. TGI is Hugging Face's server and focuses on production features such as metrics and tracing and safe defaults. Both use continuous batching and paged attention so on many models their speed is close. Always benchmark with your own prompts.

![vLLM as an independent project focused on throughput compared with TGI as Hugging Face's own serving tool tightly integrated with the ecosystem](../images/tgi/1785874171491-840678262.png)

*This comparison is exactly why TGI can feel especially seamless for models trained using the Hugging Face tools covered throughout this course.*

### 3.3 Important components

- The router which validates requests and builds batches and streams tokens back.
- The model shards which hold the weights and the KV cache on each GPU.
- The launcher which reads flags such as --model-id and --num-shard and --quantize and starts everything.
- Observability built in through /metrics for Prometheus and OpenTelemetry tracing.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Push the merged model to the Hub or keep it in a local folder.
> - Start the TGI Docker image with --model-id and token limits.
> - TGI downloads weights and warms up and reports how many tokens fit in the KV cache.
> - Clients call /v1/chat/completions or /generate and can stream tokens.
> - Prometheus scrapes /metrics for queue time and tokens per second.

### 4.2 Internal processing

When a request arrives the router tokenises it and checks it against max-input-tokens. It then joins the next batch. Each step the shards run prefill for new prompts and one decode step for running ones. Generated tokens go back to the router which streams them to the client as server sent events. During warm up TGI measures free GPU memory and sets how many total tokens can be in flight.

![A model checkpoint from the Hub loaded by TGI with minimal configuration applying built-in batching and quantization standard API available](../images/tgi/1785874173209-224752493.png)

*This flow is exactly how TGI turns a Hugging Face model checkpoint into a production-ready serving endpoint quickly.*

### 4.3 Data flow

Key TGI features include continuous batching and token streaming and tensor parallelism and quantisation (GPTQ AWQ bitsandbytes FP8) and grammar constrained output for JSON. Multi LoRA serving lets one base model answer with different adapters per request.

![Key TGI features including tight integration with the Hugging Face Hub and built-in support for quantization and streaming](../images/tgi/1785874174955-529410173.png)

*This is exactly the combination of features that makes TGI a natural choice for models built within the Hugging Face ecosystem.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A fine-tuned model pushed to the Hugging Face Hub gets deployed by TGI with a standard documented API making a production text generation service available quickly tightly integrated within the Hugging Face ecosystem.

![A fine-tuned model pushed to the Hugging Face Hub deployed by TGI with a standard API production text generation service available quickly](../images/tgi/1785874176518-719070080.png)

*This end-to-end view is exactly how TGI fits into a deployment pipeline built on the Hugging Face tools covered throughout this course.*

### 5.2 Component interaction

- The next lesson covers streaming inference which explains how tokens are sent back one by one.
- Transformers PEFT and TRL from Module 16 produce the checkpoints TGI loads.
- TensorRT-LLM from the previous lesson and vLLM from the Open Source Model APIs module are alternative engines.

### 5.3 Scalability considerations

One TGI container serves one model. Scale out by running more replicas behind a load balancer and scale up with --num-shard to split a large model across GPUs. Watch queue time in /metrics to decide when to add replicas.

### 5.4 Where it fits in production

TGI sits behind your API gateway as the model server. It is common in existing SageMaker and Kubernetes deployments and in Hugging Face Inference Endpoints.

---

## 6. Examples

### 6.1 Beginner example

Before you pick token limits you should know how much KV cache your GPU can hold. This script estimates it for an 8B Llama style model in bf16 (32 layers and 8 key value heads of size 128). It keeps about 2 GB for activations and CUDA overhead.

```python
layers = 32
kv_heads = 8
head_dim = 128
bytes_per_value = 2
params_billion = 8.0

kv_bytes_per_token = 2 * layers * kv_heads * head_dim * bytes_per_value
weights_gb = params_billion * 1e9 * bytes_per_value / 1e9

for gpu, memory_gb in [("L4 24 GB", 24), ("A100 40 GB", 40), ("H100 80 GB", 80)]:
    free_gb = memory_gb - weights_gb - 2
    tokens = int(free_gb * 1e9 // kv_bytes_per_token)
    print(f"{gpu}: about {tokens:,} tokens of KV cache, {tokens // 4096} chats of 4096 tokens at once")

print(f"KV cache per token: {kv_bytes_per_token // 1024} KiB")
```

Output:

```text
L4 24 GB: about 45,776 tokens of KV cache, 11 chats of 4096 tokens at once
A100 40 GB: about 167,846 tokens of KV cache, 40 chats of 4096 tokens at once
H100 80 GB: about 473,022 tokens of KV cache, 115 chats of 4096 tokens at once
KV cache per token: 128 KiB
```

On a 24 GB L4 only about 11 full length 4096 token chats fit at once. That is why max-total-tokens matters. TGI does this measurement for you at start up and prints the result.

### 6.2 Intermediate example

Start TGI with Docker on a GPU machine. Pin a specific version tag in production instead of latest.

```bash
model=myorg/support-bot-merged
volume=$PWD/data

docker run --gpus all --shm-size 1g -p 8080:80 \
  -e HF_TOKEN=$HF_TOKEN \
  -v $volume:/data \
  ghcr.io/huggingface/text-generation-inference:latest \
  --model-id $model \
  --max-input-tokens 3072 \
  --max-total-tokens 4096
```

To fit a bigger model on a small GPU add --quantize bitsandbytes-nf4 or load a GPTQ or AWQ checkpoint. To split one model across two GPUs add --num-shard 2.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team deploys their merged support bot with the Hugging Face LLM container on SageMaker which runs TGI inside. They set token limits from their prompt length data and alert on queue time from /metrics.

---

## 7. Code Implementation

### 7.1 Complete implementation

This client calls a running TGI server through its OpenAI compatible Messages API with huggingface_hub. The first call waits for the full answer. The second streams tokens as they are generated.

```python
from huggingface_hub import InferenceClient

client = InferenceClient(base_url="http://localhost:8080")

reply = client.chat_completion(
    messages=[{"role": "user", "content": "How do I reset my UPI PIN?"}],
    max_tokens=128,
    temperature=0.2,
)
print(reply.choices[0].message.content)

for chunk in client.chat_completion(
    messages=[{"role": "user", "content": "Explain EMI in two lines."}],
    max_tokens=64,
    stream=True,
):
    print(chunk.choices[0].delta.content or "", end="", flush=True)
print()
```

### 7.2 Code explanation

- InferenceClient(base_url=...) points at your own TGI server instead of a Hub hosted model.
- chat_completion sends chat messages. TGI applies the model's chat template from tokenizer_config.json.
- stream=True returns chunks. Each chunk carries a small piece of text in delta.content.
- The openai Python client also works if you set base_url to http://localhost:8080/v1.

### 7.3 Best coding practices

- Pin the TGI image version and the model revision.
- Set max-input-tokens and max-total-tokens from real prompt length data and not the model maximum.
- Use the Messages API so the chat template is applied the same way as in training.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- TGI itself which is open source on GitHub under the Apache 2.0 licence.
- huggingface_hub InferenceClient and the openai client to call it.
- Transformers PEFT and TRL upstream to train and merge the model.

### 8.2 Frameworks

Amazon SageMaker's Hugging Face LLM containers and Google Cloud's Hugging Face deep learning containers package TGI for managed deployment.

### 8.3 Tools

Prometheus and Grafana read /metrics. The text-generation-benchmark tool that ships with TGI measures latency and throughput at different batch sizes.

### 8.4 When to use each

Use TGI when you already run it or when you rely on SageMaker or Hugging Face containers built on it. For new projects that need the newest models and features compare vLLM and SGLang first. Use TensorRT-LLM when you are committed to NVIDIA and need maximum speed.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Production features out of the box such as metrics and tracing and health checks and streaming.
- Reads standard Hugging Face folders and chat templates directly.
- Supports quantised checkpoints and multi GPU sharding and multi LoRA serving.

### 9.2 Drawbacks

- It is in maintenance mode so new model architectures and features may arrive late or not at all.
- On some workloads vLLM or SGLang give higher throughput.

### 9.3 Trade-offs

TGI trades some specialized performance optimization for exceptional ease of integration within the Hugging Face ecosystem.

### 9.4 Common mistakes

- Setting max-total-tokens to the model's full context window and running out of KV cache with only a few users.
- Forgetting --shm-size for multi GPU sharding so shards cannot talk to each other.
- Using the raw /generate route with a chat model and skipping its chat template.

---

## 10. Best Practices

### 10.1 Industry standards

Teams treat the LLM server as a replaceable component behind an OpenAI compatible API. That makes it easy to move between TGI and vLLM and SGLang as projects evolve.

### 10.2 Optimization techniques

Tune max-batch-prefill-tokens and max-total-tokens to your traffic. Use a quantised checkpoint when memory is the limit and add replicas when queue time grows.

### 10.3 Performance recommendations

Benchmark TGI against vLLM or TensorRT-LLM for the specific workload to confirm it meets throughput requirements.

---

## 11. Real Company Usage

### 11.1 Hugging Face

Hugging Face built TGI to power its Inference Endpoints and HuggingChat before releasing it as open source.

### 11.2 Amazon

The Hugging Face LLM inference containers on Amazon SageMaker are based on TGI and are a documented way to deploy open models there.

### 11.3 Google

Google Cloud offers Hugging Face deep learning containers that include TGI for serving open models on Vertex AI and GKE.

### 11.4 Model publishers

Many open model releases such as Llama and Gemma and Mistral were served with TGI on Hugging Face at launch. Newer releases increasingly document vLLM and SGLang first.

### 11.5 Production architecture

A typical production pipeline built around the Hugging Face ecosystem uses TGI as its natural well-integrated serving choice.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Start TGI with a small model such as a 0.5B or 1B instruct model on a GPU or on a free cloud notebook. Write a load test that sends 20 concurrent chat requests and records time to first token and total time.

### 12.2 Step-by-step implementation

1. Run the TGI container with a small model and modest token limits.
2. Call it once with InferenceClient to confirm the chat template works.
3. Send 20 concurrent streaming requests with asyncio and record time to first token for each.
4. Read /metrics and compare queue time with your own measurements.

### 12.3 Production-ready approach

A production-ready approach pins the image and model revision and sets token limits from data. It runs replicas behind a load balancer with health checks and scrapes /metrics for alerts.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a checkpoint without a chat template or with missing tokenizer files so the Messages API fails or answers badly. Another is a start up crash because max-total-tokens does not fit in the KV cache that TGI measured during warm up.

### 13.2 Debugging techniques

Read the start up log. TGI prints the model config and the number of tokens it can hold. Call /info to see the loaded model and limits. Test the same prompt with plain transformers to rule out a model problem.

### 13.3 Monitoring

Watch queue time and time per output token and batch size from /metrics. Rising queue time with full batches means you need more replicas.

### 13.4 Logging

Log the checkpoint version and TGI configuration used for every production deployment.

### 13.5 Security

Put TGI behind an authenticated gateway because it has no user accounts of its own. Only load checkpoints from trusted repos and keep HF_TOKEN out of logs.

### 13.6 Cost optimization

TGI's built-in quantization support can meaningfully reduce memory and hardware costs for a production deployment.

---

## 14. Summary

### 14.1 Key takeaways

- TGI is Hugging Face's open source LLM server with continuous batching and streaming and an OpenAI compatible API.
- max-input-tokens and max-total-tokens control how many users fit in GPU memory.
- It entered maintenance mode in late 2025 so compare vLLM and SGLang for new projects.

### 14.2 Important points to remember

- Pin image and model versions.
- Use the Messages API so the chat template is applied.
- The next lesson covers streaming inference which sends generated text back token by token.

### 14.3 Quick revision

TGI serves Hugging Face models over HTTP with continuous batching and streaming and metrics. Size token limits to your GPU memory and note its maintenance mode status. The next lesson covers streaming inference.

