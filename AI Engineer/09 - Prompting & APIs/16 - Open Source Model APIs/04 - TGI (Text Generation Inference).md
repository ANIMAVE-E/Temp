# TGI (Text Generation Inference)

*AI Engineer › Prompting & APIs › Open Source Model APIs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/tgi-text-generation-inference

The previous lesson covered the Hugging Face Inference API where someone else hosts the model. This lesson covers TGI (Text Generation Inference). TGI is Hugging Face's open source server for running text generation models on your own GPUs and serving many users at the same time.

![A text generation model deployed with TGI served efficiently for many concurrent requests resulting in fast production-grade text generation responses](../images/tgi-text-generation-inference/1785912881544-615477449.png)

*This is exactly what TGI provides: a dedicated server that serves text generation models efficiently even under many concurrent requests.*

---

## 1. Introduction

### 1.1 What is it?

TGI (Text Generation Inference) is an open source inference server from Hugging Face. You start it with a model ID from the Hub and it exposes an HTTP API for text generation. Inside it combines a Rust web server called the router with Python model shards that run the model on one or more GPUs. Hugging Face used it for years to power its own hosted inference and HuggingChat.

An important update for 2026: in late 2025 Hugging Face put TGI into maintenance mode. It still works and still receives small fixes but new features now go into engines such as vLLM and SGLang and Hugging Face points new projects towards them. You will still meet TGI in many existing deployments and its ideas are shared by every modern serving engine so it is worth understanding.

### 1.2 Why does it exist?

Running a model with a plain transformers script and a simple Flask route works for one user. With fifty users it falls apart because each request waits for the previous one and the GPU sits idle between tokens. TGI exists to keep the GPU busy. It batches requests together, manages GPU memory for the attention cache and streams tokens back as soon as they are ready.

### 1.3 Why should you learn it?

vLLM, covered earlier in this module, solves the same problem. Seeing TGI next to it shows you which ideas are common to all serving engines: continuous batching, paged attention, streaming and an OpenAI compatible API. Those ideas matter more than any one tool and they also explain the latency and cost numbers you see from hosted APIs.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a busy dosa counter at a South Indian restaurant. A home cook makes one dosa, serves it and only then starts the next. The counter cook spreads batter for several orders on a big tawa at once and adds a new dosa the moment a space frees up. TGI's continuous batching is that big tawa. New requests join the batch as soon as an older one finishes instead of waiting for the whole batch.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An edtech startup self hosted a 7B doubt solving model with a simple Python server. At exam time hundreds of students asked questions at once and answers took over a minute. Moving the same model behind TGI on the same GPU let many requests share each forward pass and the wait dropped to a few seconds.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The Hugging Face Inference API covered in the previous lesson is a hosted option. TGI instead is software you deploy yourself giving you a dedicated optimized server for your own infrastructure.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Continuous batching | New requests join the running batch at every generation step instead of waiting for the current batch to finish |
| KV cache | The stored attention keys and values for tokens already processed so they are not recomputed for every new token |
| Paged attention | Storing the KV cache in small fixed size blocks so GPU memory is not wasted and more requests fit at once |
| Prefill and decode | Prefill processes the whole prompt in one pass. Decode then generates one new token per step |
| Token streaming | Sending each generated token to the client as soon as it is produced using Server Sent Events |
| Sharding | Splitting one model across several GPUs with tensor parallelism using the --num-shard option |
| Throughput | Total tokens or requests the server completes per second across all users |

### 3.2 Fundamental principles

A naive server runs one request at a time from start to finish. TGI treats generation as a loop of steps. At each step it runs one forward pass for every active request together, appends one token to each and then removes finished requests and adds waiting ones. The GPU does far more useful work per second this way. The cost is that one user's latency now depends a little on how busy the server is.

![Basic serving setup handling requests without specialized optimization compared with TGI being a dedicated server purpose-built for efficient text generation](../images/tgi-text-generation-inference/1785912884297-601602618.png)

*This comparison shows exactly what makes TGI valuable: purpose-built serving optimizations a basic setup lacks.*

### 3.3 Important components

- The launcher. It reads your options such as --model-id and --num-shard, downloads the weights and starts the other parts.
- The router written in Rust. It serves the HTTP API, validates requests, queues them and forms batches.
- The model shards written in Python. Each shard runs on one GPU and holds part of the model. The router talks to them over gRPC.
- The KV cache manager inside the shards that uses paged attention to fit as many requests as possible in GPU memory.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - You start the TGI Docker container with a model ID from the Hub.
> - The launcher downloads the weights and starts one shard per GPU.
> - The router receives HTTP requests and puts them in a queue.
> - At each step the router builds a batch and the shards run one forward pass for all of it.
> - Tokens stream back to each client and finished requests leave the batch.

### 4.2 Internal processing

When a request arrives the router checks that its input and max_new_tokens fit within the limits you set with --max-input-tokens and --max-total-tokens. It then waits in the queue. When there is room the request goes through prefill where the whole prompt is processed and its KV cache is filled. After that it joins the decode batch and receives one token per step. When it hits max_new_tokens or an end of sequence token it leaves the batch and its cache blocks are freed for the next request.

![Deploying a text generation model behind a TGI server TGI loading the model and applying serving optimizations server handling many concurrent generation requests efficiently application receiving fast production-grade responses](../images/tgi-text-generation-inference/1785912886128-470905244.png)

*This flow is exactly the practical process behind serving a text generation model efficiently at scale with TGI.*

### 4.3 Data flow

The client sends JSON to one of three main routes. POST /generate takes inputs and a parameters object and returns the full generated_text. POST /generate_stream takes the same body and returns Server Sent Events where each line starting with data: carries one token. POST /v1/chat/completions accepts the OpenAI chat format so existing OpenAI code can talk to TGI. GET /health tells a load balancer the server is ready and GET /metrics exposes Prometheus metrics such as queue size and batch size. Inside the server TGI also uses fast attention kernels such as Flash Attention to speed up each step.

![Key TGI features including continuous batching grouping requests efficiently token streaming sending output as it is generated and optimized attention speeding up generation internally](../images/tgi-text-generation-inference/1785912887929-523480105.png)

*Recognizing these features together is exactly what a developer needs to understand why TGI performs well under production load.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A typical deployment puts a load balancer or API gateway in front of one or more TGI containers. Each container owns one or more GPUs and serves a single model. The gateway handles authentication and rate limits. TGI handles batching and generation. Prometheus scrapes /metrics from every container and a dashboard shows queue time, tokens per second and GPU memory.

![An application needing high-throughput production-grade text generation model deployed behind a TGI server instance TGI efficiently batching and serving many concurrent requests application receiving fast reliable generation responses at scale](../images/tgi-text-generation-inference/1785912889644-903363240.png)

*This end-to-end view is exactly how TGI fits into a real application needing efficient production-grade text generation.*

### 5.2 Component interaction

- vLLM, covered earlier in this module, is the closest alternative and is where most new self hosted deployments go today.
- The Hugging Face Inference API from the previous lesson is the hosted option. Hugging Face also offers TGI inside its paid Inference Endpoints product.
- Streaming from the OpenAI APIs module works the same way here since TGI streams tokens with Server Sent Events.
- The next lesson covers LM Studio, a desktop app for running models locally on your own laptop.

### 5.3 Scalability considerations

One TGI container scales up by fitting more requests into the batch. The limit is GPU memory for the KV cache. Longer prompts and longer outputs mean fewer requests fit at once. To scale further you run more containers behind a load balancer or shard a large model across several GPUs with --num-shard. Quantisation options such as AWQ, GPTQ or bitsandbytes reduce memory per model and leave more room for the cache.

### 5.4 Where it fits in production

TGI fits when you must keep data on your own servers or have steady traffic large enough that paying for your own GPUs is cheaper than a per token API. For a brand new project in 2026 compare it with vLLM and SGLang first because TGI no longer receives major new features.

---

## 6. Examples

### 6.1 Beginner example

Start a small model with Docker on a machine with an NVIDIA GPU. The container listens on port 80 and we map it to 8080 on the host. The data folder caches weights so restarts are fast. Pin a specific image version in production instead of latest.

```bash
model=Qwen/Qwen2.5-1.5B-Instruct
volume=$PWD/data

docker run --gpus all --shm-size 1g -p 8080:80 -v $volume:/data \
  ghcr.io/huggingface/text-generation-inference:latest \
  --model-id $model --max-input-tokens 2048 --max-total-tokens 4096

curl http://localhost:8080/generate \
  -H "Content-Type: application/json" \
  -d '{"inputs": "What is a GPU?", "parameters": {"max_new_tokens": 50}}'
```

The same server can be called from Python with the huggingface_hub client. Passing base_url makes InferenceClient talk to your own TGI server instead of Hugging Face.

```python
from huggingface_hub import InferenceClient

client = InferenceClient(base_url="http://localhost:8080", timeout=60)

answer = client.text_generation(
    "What is a GPU? Answer in two lines.",
    max_new_tokens=80,
)
print(answer)

for token in client.text_generation(
    "List three Indian rivers.",
    max_new_tokens=60,
    stream=True,
):
    print(token, end="", flush=True)
print()
```

### 6.2 Intermediate example

This script fires 32 chat requests at the same moment through TGI's OpenAI compatible route. With continuous batching the total time is close to the time of a few single requests and not 32 times longer. Change n and watch how total throughput rises while each user's latency grows only slowly.

```python
import asyncio
import time
from openai import AsyncOpenAI

client = AsyncOpenAI(base_url="http://localhost:8080/v1", api_key="not-needed")

async def ask(i):
    start = time.perf_counter()
    result = await client.chat.completions.create(
        model="tgi",
        messages=[{"role": "user", "content": f"Give one tip for learning Python. Tip number {i}."}],
        max_tokens=60,
    )
    return time.perf_counter() - start, result.usage.completion_tokens

async def main(n=32):
    start = time.perf_counter()
    results = await asyncio.gather(*(ask(i) for i in range(n)))
    total = time.perf_counter() - start
    tokens = sum(t for _, t in results)
    slowest = max(s for s, _ in results)
    print(f"{n} requests in {total:.1f}s, slowest {slowest:.1f}s, {tokens / total:.0f} tokens per second overall")

asyncio.run(main())
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Before it entered maintenance mode TGI powered Hugging Face's own hosted inference and HuggingChat. It is also the engine behind many Inference Endpoints deployments and was offered in managed form by cloud platforms such as Amazon SageMaker through Hugging Face's LLM containers.

---

## 7. Code Implementation

### 7.1 Complete implementation

The program below builds requests for the /generate and /generate_stream routes and parses a streamed reply. It runs offline using sample stream lines in the exact shape TGI sends so you can see the format without a GPU.

```python
import json

TGI_URL = "http://localhost:8080"

def build_generate_request(prompt, max_new_tokens=100, stream=False, temperature=None):
    parameters = {"max_new_tokens": max_new_tokens}
    if temperature is not None:
        parameters["do_sample"] = True
        parameters["temperature"] = temperature
    path = "/generate_stream" if stream else "/generate"
    return {"url": TGI_URL + path, "json": {"inputs": prompt, "parameters": parameters}}

def read_stream(lines):
    text = ""
    for line in lines:
        if not line.startswith("data:"):
            continue
        event = json.loads(line[len("data:"):])
        if not event["token"]["special"]:
            text += event["token"]["text"]
    return text

if __name__ == "__main__":
    plain = build_generate_request("Explain continuous batching in one sentence.", max_new_tokens=60)
    print(plain["url"], plain["json"])

    streaming = build_generate_request("Write a haiku about Mumbai rain.", 40, stream=True, temperature=0.7)
    print(streaming["url"], streaming["json"])

    sample_events = [
        'data:{"index":1,"token":{"id":101,"text":"Rain","logprob":-0.4,"special":false},"generated_text":null,"details":null}',
        'data:{"index":2,"token":{"id":102,"text":" on","logprob":-0.2,"special":false},"generated_text":null,"details":null}',
        'data:{"index":3,"token":{"id":103,"text":" Marine Drive","logprob":-0.9,"special":false},"generated_text":null,"details":null}',
        'data:{"index":4,"token":{"id":2,"text":"</s>","logprob":-0.1,"special":true},"generated_text":"Rain on Marine Drive","details":null}',
    ]
    print("Streamed text:", read_stream(sample_events))
```

Output:

```text
http://localhost:8080/generate {'inputs': 'Explain continuous batching in one sentence.', 'parameters': {'max_new_tokens': 60}}
http://localhost:8080/generate_stream {'inputs': 'Write a haiku about Mumbai rain.', 'parameters': {'max_new_tokens': 40, 'do_sample': True, 'temperature': 0.7}}
Streamed text: Rain on Marine Drive
```

### 7.2 Code explanation

- build_generate_request picks /generate or /generate_stream. Streaming in TGI is chosen by the route and not by a flag inside parameters.
- TGI decodes greedily by default. Setting temperature only has an effect with do_sample set to true which is why both are added together.
- read_stream keeps only lines starting with data:, parses the JSON and joins the token texts. Special tokens such as the end of sequence marker are skipped.
- The last event also carries generated_text with the full answer which is handy if you only need the final result.

### 7.3 Best coding practices

- Always set max_new_tokens. Very long generations hold a slot in the batch and slow everyone else.
- Use streaming for user facing features so the first words appear in well under a second.
- Set server side limits with --max-input-tokens, --max-total-tokens and --max-concurrent-requests so one bad client cannot exhaust GPU memory.
- Wait for GET /health to succeed before sending traffic because loading a large model can take minutes.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The TGI Docker image from ghcr.io/huggingface/text-generation-inference which bundles the launcher, router and shards.
- huggingface_hub InferenceClient with base_url pointing at your server for text_generation and chat_completion.
- The OpenAI SDK with base_url set to your server's /v1 path, using the Messages API.
- LangChain's langchain-huggingface package which can point HuggingFaceEndpoint at a TGI URL.

### 8.2 Frameworks

TGI usually runs on Kubernetes or a managed container service with GPU nodes. Hugging Face Inference Endpoints and Amazon SageMaker have both offered TGI as a ready made serving container so you choose a model and hardware and they run the server.

### 8.3 Tools

Use load testing tools such as k6 or Locust to send realistic concurrent traffic before launch. TGI also ships a text-generation-benchmark tool for measuring prefill and decode speed at different batch sizes. Prometheus and Grafana read its /metrics route.

### 8.4 When to use each

Use TGI if you already run it or use Inference Endpoints that are built on it. Use vLLM or SGLang for new self hosted GPU deployments. Use the hosted Inference API for prototypes and Ollama or LM Studio for local development on a laptop.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Continuous batching and paged attention give much higher throughput than serving one request at a time.
- Token streaming and an OpenAI compatible chat route make it easy to plug into existing apps.
- Built in support for tensor parallelism, quantisation, Prometheus metrics and OpenTelemetry tracing.
- Grammar guided generation can force output to follow a JSON schema.

### 9.2 Drawbacks

- You run and pay for the GPUs yourself and you are responsible for uptime.
- Setup and tuning take more effort than calling a hosted API.
- TGI is in maintenance mode so newer model architectures and optimisations may arrive in vLLM or SGLang first or only.

### 9.3 Trade-offs

TGI trades some deployment effort for significant serving efficiency and control over your own infrastructure.

### 9.4 Common mistakes

- Not setting max_new_tokens so a few long generations hold batch slots and slow everyone down.
- Setting temperature without do_sample and wondering why the output never changes.
- Underestimating GPU memory. The weights fit but there is little left for the KV cache so only a handful of requests run at once.
- Exposing the TGI port directly to the internet without authentication.

---

## 10. Best Practices

### 10.1 Industry standards

Teams load test with realistic prompt and output lengths before launch, pin the image version, put an authenticated gateway in front of TGI and alert on queue time and error rate.

### 10.2 Optimization techniques

Quantise the model with AWQ or GPTQ to free memory for the KV cache. Keep prompts short and reuse a fixed system prompt so prefix caching in TGI 3 can skip repeated work. Tune --max-batch-prefill-tokens so long prompts do not stall the decode steps of other users.

### 10.3 Performance recommendations

Watch time to first token and tokens per second per user under concurrent load and not only for a single request. If the queue keeps growing add another replica rather than raising limits until memory runs out.

---

## 11. Real Company Usage

### 11.1 Hugging Face

Hugging Face built TGI and used it to serve models in its hosted inference products and in HuggingChat.

### 11.2 Managed cloud offerings

Hugging Face Inference Endpoints lets you pick TGI as the serving container for a dedicated model. Amazon SageMaker has offered Hugging Face LLM inference containers based on TGI so AWS customers can deploy open models without building their own server.

### 11.3 Teams moving between engines

Because TGI, vLLM and SGLang all expose an OpenAI compatible chat route many teams keep their application code the same and swap the engine underneath. This is one reason the move from TGI to newer engines has been gradual and low risk.

### 11.4 Production architecture

A typical production architecture deploys TGI behind a load balancer sized appropriately for expected concurrent traffic monitored for throughput and latency.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Run TGI locally or on a cloud GPU with a small instruct model and build a client that compares plain and streamed responses and measures how throughput changes as concurrent users grow.

### 12.2 Step-by-step implementation

1. Start TGI with Docker and a 1B to 3B instruct model. Wait for GET /health to return success.
2. Call /generate with curl and then with InferenceClient.text_generation.
3. Stream a reply with stream=True and print time to first token.
4. Run the async load script with 1, 8 and 32 concurrent requests and record total time and tokens per second.
5. Open /metrics in the browser and find the queue size and batch size metrics while the load test runs.

### 12.3 Production-ready approach

A production ready version puts TGI behind an authenticated gateway, pins the image version, sets input and output limits, scrapes /metrics with Prometheus and keeps a load test in CI so a new model or config does not silently cut throughput.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common problems are CUDA out of memory at startup because the model plus cache does not fit, 422 validation errors when inputs plus max_new_tokens exceed --max-total-tokens and a 429 overloaded error when --max-concurrent-requests is reached.

### 13.2 Debugging techniques

Read the launcher logs first because they show weight download, sharding and memory warnings. Call GET /info to confirm the model, dtype and limits the server actually started with. Compare single request latency with loaded latency to tell whether slowness comes from the model or from queueing.

### 13.3 Monitoring

Monitor queue size, batch size, time to first token, tokens per second, request errors and GPU memory. TGI exposes most of these on /metrics.

### 13.4 Logging

Log request IDs, input and output token counts and latency for each call. TGI can also send OpenTelemetry traces so you can follow one request through gateway, router and model.

### 13.5 Security

TGI itself has no user accounts. Keep it on a private network and put an API gateway with authentication and rate limits in front of it. Never expose port 8080 directly to the internet.

### 13.6 Cost optimization

Use the smallest model and GPU that meet your quality and latency targets. Quantisation can let a model fit on a cheaper GPU. Scale replicas down at night if your traffic is mostly during Indian business hours.

---

## 14. Summary

### 14.1 Key takeaways

- TGI is Hugging Face's open source server for self hosting text generation models with high throughput.
- Continuous batching, paged attention and token streaming are the core ideas behind its efficiency.
- It exposes /generate, /generate_stream and an OpenAI compatible /v1/chat/completions route.
- TGI entered maintenance mode in late 2025 so compare it with vLLM and SGLang for new projects.

### 14.2 Important points to remember

- Set max_new_tokens and server side limits to protect GPU memory.
- Set do_sample with temperature if you want sampled output.
- Put authentication in front of TGI because it has none built in.
- The next lesson covers LM Studio, a desktop app for running models locally.

### 14.3 Quick revision

TGI is a self hosted server that keeps the GPU busy by batching many generation requests together and streaming tokens back. You start it with Docker and a model ID and call it over HTTP or with OpenAI style clients. It is now in maintenance mode but its ideas apply to every serving engine. The next lesson covers LM Studio, a desktop app for running models locally.

