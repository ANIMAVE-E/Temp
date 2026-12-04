# How to Deploy Fine-Tuned Models

*AI Engineer › Fine-Tuning › Interview & System Design Topics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/how-to-deploy-fine-tuned-models

The previous lesson decided when a fine-tuned model is good enough to ship. This lesson covers the next interview and system design question: how do you deploy it? You will learn the two main packaging choices (merged weights or base plus adapters) and how serving engines work. You will also learn how to roll out safely and what to monitor once real traffic arrives.

![An approved fine-tuned model packaged served and routed traffic to resulting in the model live and answering real requests](../images/how-to-deploy-fine-tuned-models/1785876364384-586698562.png)

*This is exactly the process this lesson covers: taking an approved fine-tuned model and getting it live serving real production traffic.*

---

## 1. Introduction

### 1.1 What is it?

Deploying a fine-tuned model means turning a training artifact into a reliable service. You package the weights with the right tokenizer and chat template. You choose a serving engine and hardware. You expose an API with authentication and limits. You release gradually with monitoring and a fast rollback. For LoRA models there is an extra choice: merge the adapter into the base weights or keep it separate and load it at serving time.

### 1.2 Why does it exist?

A model in a notebook answers one request at a time and fails silently. Production traffic needs many requests served together with predictable latency. It needs versioning so you know which model gave which answer and a way back when a release goes wrong. LLM serving also has its own resource that ordinary web services do not have: the KV cache. Its size decides how many users one GPU can serve.

### 1.3 Why should you learn it?

Many fine-tuning projects stall between a good evaluation and a working service. Interviewers ask how you would deploy a fine-tuned model to see whether you know about merging versus multi-LoRA serving and continuous batching. They also want to hear about quantization for serving and canary releases and the metrics that matter such as time to first token.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A chef who perfects a new biryani in the test kitchen does not put it on the menu of every outlet on day one. It goes to one outlet first with the old recipe ready to bring back. The kitchen measures how fast orders go out and how many plates come back unfinished. Only then does it roll out to all outlets. Deploying a fine-tuned model follows the same steps.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A Pune SaaS company has fine-tuned LoRA adapters for three enterprise customers on top of the same 8B base model. Running three separate GPU servers for three merged models triples cost while each server sits mostly idle. They also need to roll out a new adapter version for one customer without touching the other two. And they need to roll it back within minutes if complaints rise.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Adapter loading and adapter merging and model export and TGI and TensorRT-LLM and streaming inference were each covered in the Inference and Serving module. Deployment strategies were covered in the Production Fine-Tuning module. This lesson combines them into one deployment plan.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Serving engine | Software such as vLLM or SGLang or TGI or TensorRT-LLM that runs the model and batches requests efficiently |
| Merged model | Base weights with the LoRA update added in so it is served like any normal model |
| Multi-LoRA serving | One base model in GPU memory with many small adapters chosen per request |
| Continuous batching | Adding and removing requests from the running batch at every generation step |
| KV cache | Stored attention keys and values for every token in flight. It is the main memory cost of serving |
| TTFT | Time to first token: how long a user waits before the answer starts |
| Canary release | Sending a small share of traffic to the new version before a full rollout |
| Rollback | Switching traffic back to the previous version quickly when the new one misbehaves |

### 3.2 Fundamental principles

Running inference in a notebook is fine for testing but it has no batching or versioning or monitoring. A production deployment adds all three. For LoRA models the first design choice is how to package the model.

| Aspect | Merged model | Base plus adapters (multi-LoRA) |
|---|---|---|
| Inference speed | Same as the base model | Small extra cost for the adapter matmuls |
| GPU memory | One full model per fine-tuned variant | One base plus a few MB to a few hundred MB per adapter |
| Many variants | Expensive because each needs its own copy | Cheap and many adapters share one GPU |
| Further quantization | Easy: quantize the merged model with AWQ or GPTQ or FP8 | Base can be quantized while adapters stay in 16-bit |
| Release and rollback | Swap the whole model | Swap one adapter without touching others |
| Best for | One high traffic model | Many customers or tasks on the same base |

![Notebook inference being fine for testing but not real users compared with a served deployment being scalable monitored and ready for real traffic](../images/how-to-deploy-fine-tuned-models/1785876368027-993789377.png)

*This comparison is exactly why a proper serving setup matters once a model moves beyond testing and into real use.*

### 3.3 Important components

- Model package: weights in safetensors plus tokenizer and chat template and generation settings such as stop tokens.
- Serving engine with continuous batching and paged KV cache such as vLLM or SGLang or TGI or TensorRT-LLM.
- API layer: OpenAI compatible endpoint behind a gateway with authentication and rate limits and request size limits.
- Model registry: which version is live and where its files are and which evaluation report approved it.
- Rollout control: canary or A/B traffic split and a one step rollback.
- Monitoring: TTFT and tokens per second and error rate and queue length and KV cache use and quality signals.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Package: merge the adapter into a bf16 base or keep it separate. Save the tokenizer and chat template with it.
> - Optionally quantize the merged model for serving and run the evaluation suite again on the exact served artifact.
> - Choose the engine and GPU from model size and KV cache needs and expected concurrency.
> - Deploy behind an API gateway with authentication and rate limits.
> - Load test with realistic prompt and output lengths and check TTFT and throughput.
> - Release to a small share of traffic and compare live metrics with the current version.
> - Roll out fully or roll back. Keep the previous version ready for a quick switch.

### 4.2 Internal processing

Merging computes W plus (alpha over r) times BA for every adapted layer and writes the result as normal weights. So the served model has no adapter overhead. For a QLoRA adapter reload the base in bf16 before merging and do not merge into the 4-bit model. Inside the engine continuous batching lets new requests join the running batch at every step instead of waiting for the whole batch to finish. Paged attention stores the KV cache in fixed size blocks like virtual memory pages so little memory is wasted. With multi-LoRA serving the engine groups requests by adapter and applies each adapter's small matmuls next to the shared base computation.

![Model exported or merged serving engine chosen model deployed behind an API with monitoring and rollback model serving real production traffic](../images/how-to-deploy-fine-tuned-models/1785876369848-332752852.png)

*This flow is exactly the practical sequence a team follows to move a fine-tuned model from an approved checkpoint into live production.*

### 4.3 Data flow

Common deployment options include self-hosted serving with vLLM or SGLang or TGI and managed cloud endpoints and on-device deployment with GGUF and llama.cpp or Ollama. In a self-hosted setup a request flows from the client to the gateway for authentication and limits. It then goes to the router that picks the model version and on to the engine. Tokens stream back to the client. A short answer you can give in an interview:

> 💡 **Sample interview answer**
> 
> If it is one high traffic model I merge the LoRA adapter into a bf16 base and optionally quantize it with AWQ or FP8. I re-run the evaluation on that exact artifact and serve it with vLLM behind an OpenAI compatible API. If there are many variants on the same base I serve the base once with multi-LoRA and load adapters per request. I size GPUs from weights plus KV cache for the expected concurrency and load test for TTFT and throughput. I release as a canary with the previous version kept warm for rollback. I monitor latency and errors and KV cache use and quality signals.

![Common deployment options including self-hosted serving with vLLM or TGI managed cloud endpoints and edge or on-device deployment](../images/how-to-deploy-fine-tuned-models/1785876371411-108921849.png)

*Choosing among these options is exactly the practical decision a team makes based on scale cost and latency needs.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The architecture has a model registry and object store holding approved artifacts. A deployment service starts engine replicas on GPU nodes such as Kubernetes pods. An API gateway handles authentication and rate limits and the canary traffic split. A monitoring stack collects engine metrics and application feedback. Rollback is a registry change that points the router back to the previous version.

![A fine-tuning pipeline combining model export serving engine and API layer with monitoring logging and rollback model serving live production traffic](../images/how-to-deploy-fine-tuned-models/1785876374217-505836226.png)

*This end-to-end view is exactly how deployment fits as the final stage connecting a fine-tuned model to real users.*

### 5.2 Component interaction

- Adapter Loading and Adapter Merging and Model Export in the Inference and Serving module explain the packaging step.
- TGI and TensorRT-LLM and Streaming Inference in the same module cover engines and token streaming.
- Deployment Strategies in the Production Fine-Tuning module covers canary and blue green and A/B releases.
- How to Evaluate Fine-Tuned Models in the previous lesson provides the gate that approves an artifact.
- The next lesson covers how to build an enterprise fine-tuning pipeline that ties training and evaluation and deployment together.

### 5.3 Scalability considerations

Throughput per GPU is limited mainly by KV cache memory. For Llama 3.1 8B each token in flight needs about 128 KB of KV cache in bf16. So 40 GB of free memory holds roughly 300 thousand tokens. That is about 37 concurrent requests of 8192 tokens each. Scale out with more replicas behind a load balancer. Autoscale on queue length or KV cache use rather than CPU. Keep a minimum number of warm replicas because loading large weights can take minutes.

### 5.4 Where it fits in production

Deployment is the last stage of the fine-tuning lifecycle and the first stage of operations. From here production logs and user feedback flow back into new training data and new test cases. Each new version goes through the same evaluation gate and the same gradual release.

---

## 6. Examples

### 6.1 Beginner example

Merge a small fine-tuned model and convert it to GGUF with llama.cpp tools. Run it locally with Ollama for personal testing. This is good for demos and offline use but not for many concurrent users.

### 6.2 Intermediate example

Serve a merged 8B model with vLLM on one 24 GB or 48 GB GPU behind an OpenAI compatible endpoint for an internal tool. Existing code that uses the OpenAI SDK only needs a new base URL and model name. Section 7 shows both commands and the client.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> The Pune SaaS company serves one Llama 3.1 8B Instruct base with vLLM multi-LoRA on two GPU replicas. Each customer's adapter is a named model in the API. A new adapter version for one customer goes live as support-v4 for 10 percent of that customer's traffic. The rest stays on support-v3. After a day of stable latency and lower escalation rates the router moves all traffic to v4 and keeps v3 loaded for a week.

---

## 7. Code Implementation

### 7.1 Complete implementation

First prove that merging is safe. This script builds a tiny random Llama model on CPU so nothing is downloaded. It trains nothing but gives the LoRA adapter non zero weights and saves it. Then it reloads base plus adapter and merges and saves and reloads the merged model. It checks that all three give the same logits.

```python
import tempfile

import torch
from peft import LoraConfig, PeftModel, get_peft_model
from transformers import AutoModelForCausalLM, LlamaConfig, LlamaForCausalLM
from transformers.utils import logging

logging.disable_progress_bar()
torch.manual_seed(0)
config = LlamaConfig(vocab_size=1000, hidden_size=64, intermediate_size=128,
                     num_hidden_layers=2, num_attention_heads=4, num_key_value_heads=2)

with tempfile.TemporaryDirectory() as tmp:
    LlamaForCausalLM(config).save_pretrained(f"{tmp}/base")

    trained = get_peft_model(AutoModelForCausalLM.from_pretrained(f"{tmp}/base"),
                             LoraConfig(r=8, lora_alpha=16, target_modules="all-linear"))
    with torch.no_grad():
        for name, param in trained.named_parameters():
            if "lora_B" in name:
                param.normal_(0, 0.02)
    trained.save_pretrained(f"{tmp}/adapter")

    base = AutoModelForCausalLM.from_pretrained(f"{tmp}/base")
    served = PeftModel.from_pretrained(base, f"{tmp}/adapter").eval()
    input_ids = torch.randint(0, 1000, (1, 12))
    with torch.no_grad():
        adapter_logits = served(input_ids).logits
        merged = served.merge_and_unload()
        merged_logits = merged(input_ids).logits

    merged.save_pretrained(f"{tmp}/merged")
    reloaded = AutoModelForCausalLM.from_pretrained(f"{tmp}/merged").eval()
    with torch.no_grad():
        reloaded_logits = reloaded(input_ids).logits

print("LoRA modules left after merge:", sum("lora" in n for n, _ in merged.named_modules()))
print(f"max diff adapter vs merged: {(adapter_logits - merged_logits).abs().max().item():.1e}")
print(f"max diff merged vs reloaded: {(merged_logits - reloaded_logits).abs().max().item():.1e}")
```

Running it prints:

```text
LoRA modules left after merge: 0
max diff adapter vs merged: 2.4e-07
max diff merged vs reloaded: 0.0e+00
```

Next serve the model. Pick one of these vLLM commands. Option A serves a merged model and option B serves the base with the adapter loaded as a named model:

```bash
# Option A: serve the merged model
vllm serve ./support-v3-merged --served-model-name support-v3 --max-model-len 8192 --api-key change-me

# Option B: serve the base model and load the adapter on top
vllm serve meta-llama/Llama-3.1-8B-Instruct --enable-lora \
  --lora-modules support-v3=./adapters/support-v3 --max-lora-rank 16 --api-key change-me
```

Any OpenAI SDK client can then call it. This needs the server above to be running:

```python
from openai import OpenAI

client = OpenAI(base_url="http://localhost:8000/v1", api_key="change-me")

response = client.chat.completions.create(
    model="support-v3",
    messages=[
        {"role": "system", "content": "You are the support assistant for Acme Payments."},
        {"role": "user", "content": "How long does a refund take?"},
    ],
    temperature=0.2,
    max_tokens=300,
)
print(response.choices[0].message.content)
```

### 7.2 Code explanation

- get_peft_model adds LoRA to all linear layers. lora_B starts at zero so the script fills it with small random values to make the merge test meaningful.
- PeftModel.from_pretrained loads base plus adapter the way an adapter based server does.
- merge_and_unload adds the low rank update into the weights and removes the LoRA modules. The tiny difference of about 1e-7 is float rounding.
- The merged model saves and reloads as an ordinary model with identical logits. That is what Option A serves.
- In Option B the name before the equals sign in lora-modules becomes the model name clients send. That lets many adapters share one server.
- The client uses the normal OpenAI SDK with base_url pointing to vLLM so application code does not change.

### 7.3 Best coding practices

- Re-run the evaluation suite on the exact artifact you serve after merging or quantizing.
- Ship the tokenizer and chat template with the weights and test that the served prompt format matches training.
- Pin the engine version and the model revision in the deployment config.
- Never expose the engine port directly to the internet. Put a gateway with authentication and rate limits in front.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- vLLM: continuous batching and paged attention and multi-LoRA and an OpenAI compatible server.
- SGLang: a high throughput engine with strong prefix caching and structured output support.
- Hugging Face TGI: a production server integrated with the Hub.
- TensorRT-LLM: NVIDIA's optimised engine for maximum throughput on NVIDIA GPUs.
- llama.cpp and Ollama: CPU and laptop and edge deployment with GGUF files.

### 8.2 Frameworks

Kubernetes with KServe or Ray Serve or NVIDIA Triton manages replicas and autoscaling and traffic splits. Managed options such as Amazon SageMaker and Bedrock custom model import and Vertex AI endpoints and Azure AI Foundry hide most of the infrastructure.

### 8.3 Tools

Prometheus and Grafana collect engine metrics such as queue length and KV cache use and token throughput. Load testing tools such as Locust or the benchmark scripts that ship with vLLM measure TTFT and throughput before launch. MLflow or a model registry tracks which version is live.

### 8.4 When to use each

Use vLLM or SGLang as the default self-hosted engine. Use TensorRT-LLM when squeezing maximum throughput from NVIDIA hardware is worth the extra build steps. Use managed endpoints when the team is small and traffic is moderate. Use llama.cpp or Ollama for local or edge use.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Self-hosting keeps data inside your own infrastructure and gives full control over versions.
- Multi-LoRA serving lets many fine-tuned variants share one GPU.
- OpenAI compatible endpoints make switching between hosted and self-hosted models easy.
- Gradual releases and fast rollback limit the damage of a bad version.

### 9.2 Drawbacks

- GPU servers are costly when idle and slow to start because weights are large.
- Self-hosting needs skills in GPU drivers and engines and autoscaling and on call support.
- Quantizing for serving can change quality so every served artifact must be evaluated again.
- Adapter based serving adds some latency compared with a merged model.

### 9.3 Trade-offs

Merged models give the best speed for one variant while adapters give the best cost for many. Managed endpoints save engineering time but cost more per token at scale and give less control. Larger batches raise throughput but also raise latency for each user.

### 9.4 Common mistakes

- Merging a QLoRA adapter into the 4-bit model instead of a bf16 copy of the base.
- Forgetting the chat template or stop tokens so the served model rambles or formats answers differently from evaluation.
- Skipping load tests and discovering KV cache limits only when real traffic arrives.
- Deploying without a tested rollback path.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is versioned artifacts in a registry with an OpenAI compatible API behind a gateway. Releases go out as canaries with automatic rollback triggers. Dashboards cover latency and errors and quality.

### 10.2 Optimization techniques

Use FP8 or AWQ quantization on GPUs that support fast kernels. Enable prefix caching when many requests share a long system prompt. Use speculative decoding for latency sensitive use cases. Tune maximum batch size and context length to your real traffic.

### 10.3 Performance recommendations

Set latency targets such as TTFT under one second and a minimum tokens per second per user. Load test with real prompt and output length distributions and size replicas for peak traffic with headroom.

---

## 11. Real Company Usage

### 11.1 Google

Vertex AI lets teams deploy tuned Gemini models and open models from Model Garden to managed endpoints. Its Model Garden uses vLLM based containers for many open models.

### 11.2 OpenAI

OpenAI's hosted fine-tuning deploys each fine-tuned model as its own model ID in the same API. That is the managed version of serving many variants behind one interface.

### 11.3 Meta

Meta's Llama documentation lists vLLM and TGI and llama.cpp among the ways to run Llama models in production and locally.

### 11.4 vLLM project

vLLM began at UC Berkeley with the PagedAttention paper (2023). It is now a widely used open source engine that supports multi-LoRA serving.

### 11.5 Amazon

Amazon Bedrock Custom Model Import lets teams bring fine-tuned open model weights to a managed endpoint. SageMaker hosts large models with inference containers that use engines such as vLLM.

### 11.6 Microsoft

Azure AI Foundry supports deploying fine-tuned models to managed endpoints and supports serverless deployment for some fine-tuned models.

### 11.7 Production architecture

A typical production architecture places engine replicas behind a gateway and router with a model registry. Canary traffic splits and dashboards and a one step rollback complete the setup.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Deploy a small fine-tuned model with vLLM and put a tiny gateway in front of it that handles API keys and routes a share of traffic to a canary version.

### 12.2 Step-by-step implementation

1. Merge a LoRA adapter for a small model such as a 0.5B to 1.5B instruct model and verify logits as in section 7.
2. Start vLLM with the merged model and with the base plus adapter as two named models.
3. Write a FastAPI gateway that checks an API key and sends 10 percent of requests to the canary name.
4. Log model version and latency and output length per request.
5. Load test with 50 concurrent users and record TTFT and tokens per second for both versions.

### 12.3 Production-ready approach

A production version runs on Kubernetes with autoscaling on queue length. It reads the live version from a model registry and exports metrics to Prometheus. It rolls back automatically when error rate or latency crosses a threshold.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Typical bugs are a wrong chat template so answers differ from evaluation and missing stop tokens so the model keeps generating. Another is out of memory at startup because the maximum context length is larger than the KV cache allows. A deployment can also work in testing but fail under concurrent traffic when the batch and memory settings were never load tested.

### 13.2 Debugging techniques

Send the same prompt to the training stack and the served endpoint and compare outputs at temperature 0. Read the engine startup log for KV cache size and maximum concurrency. Under load check queue length and KV cache use before blaming the model.

### 13.3 Monitoring

Monitor TTFT and inter token latency and throughput and error rate and queue length and KV cache use. Also track product signals such as thumbs down rate and escalations per model version.

### 13.4 Logging

Log model version and adapter name and prompt and output token counts and latency for every request. Store prompts and outputs only where policy allows and mask personal data.

### 13.5 Security

Put authentication and rate limits and request size limits in the gateway. Load only safetensors weights from trusted sources. Treat the endpoint as an attack surface for prompt injection and data extraction.

### 13.6 Cost optimization

Serve many adapters on one base instead of many merged copies. Quantize for serving where quality allows. Scale replicas with traffic while keeping a small warm minimum. Use prefix caching for long shared system prompts.

---

## 14. Summary

### 14.1 Key takeaways

- Package the model with its tokenizer and chat template. Merge for one high traffic model or serve base plus adapters for many variants.
- Use an engine with continuous batching and paged KV cache such as vLLM or SGLang behind an OpenAI compatible API and a gateway.
- Size GPUs from weights plus KV cache and confirm with load tests.
- Release gradually with monitoring and a fast rollback.

### 14.2 Important points to remember

- Merge QLoRA adapters into a bf16 base and evaluate the served artifact again.
- Never expose the engine directly to the internet.
- Monitor TTFT and KV cache use and quality signals per version.
- The next lesson covers how to build an enterprise fine-tuning pipeline.

### 14.3 Quick revision

Choose merged weights or multi-LoRA serving. Serve with vLLM or a similar engine behind a secured OpenAI compatible gateway. Size for KV cache and load test. Release as a canary and keep rollback ready. The next lesson covers how to build an enterprise fine-tuning pipeline.

