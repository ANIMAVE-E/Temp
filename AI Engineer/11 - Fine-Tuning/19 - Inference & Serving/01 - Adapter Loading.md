# Adapter Loading

*AI Engineer › Fine-Tuning › Inference & Serving* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/adapter-loading

The previous module ended with video models and closed out multimodal fine-tuning. This module moves from training to serving. It starts with adapter loading. You keep one base model in GPU memory and attach a small trained LoRA adapter to it at inference time instead of baking the adapter into the weights.

![A frozen base model already deployed with an adapter loaded alongside it at runtime behaving as if fine-tuned instantly](../images/adapter-loading/1785873510790-189308851.png)

*This is exactly what adapter loading does: it loads a trained adapter alongside an already-deployed base model at runtime making it behave as if fine-tuned instantly.*

---

## 1. Introduction

### 1.1 What is it?

Adapter loading means reading a trained adapter and attaching it to an already loaded base model when you serve requests. For LoRA the adapter is a folder with adapter_config.json and adapter_model.safetensors that holds the small A and B matrices. The base weights stay frozen and unchanged. In every layer the adapter targets the model adds the low rank update (alpha / r) × B × A on the fly.

Because the base weights never change you can keep several adapters loaded at once and pick one per request. In PEFT this is load_adapter followed by set_adapter. Serving engines such as vLLM and TGI do the same thing at scale and can even mix requests for different adapters inside one GPU batch.

### 1.2 Why does it exist?

A full fine-tuned copy of an 8B model in bf16 is about 16 GB. A LoRA adapter for the same model with rank 16 on the attention projections is usually tens of MB. With twenty customers or twenty tasks you would need twenty full copies and the GPU memory to hold them. Keeping adapters separate lets one base model serve all of them.

### 1.3 Why should you learn it?

Almost every LLM product that offers per customer customisation runs on this idea. Knowing how adapters are loaded cached and isolated tells you how many tenants one GPU can serve and where the extra latency comes from. It also sets up the next lesson on adapter merging which is the opposite choice.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A mixer grinder has one motor and several jars. You do not buy a new motor for chutney and another for dosa batter. You fit the jar you need for the job. The base model is the motor and each adapter is a jar that is small and quick to swap.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An HR tech startup in Bengaluru trains one LoRA adapter per client company so answers follow that client's own leave and reimbursement policy. With 40 clients a full model copy per client would mean 40 deployments. With adapter loading one Llama 3.1 8B deployment holds the base weights once and loads the right client adapter for each request.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Merging adapters from Module 7 (LoRA and QLoRA) folds an adapter permanently into the base weights. That is ideal for one fixed model but it removes the ability to switch. Adapter loading keeps that ability. The next lesson compares the two choices for deployment.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Base model | The frozen pretrained weights loaded once and shared by every adapter |
| Adapter checkpoint | The folder with adapter_config.json and adapter_model.safetensors that PEFT saves after training |
| Active adapter | The adapter whose update is applied in the current forward pass |
| Multi tenant serving | Serving many customers or tasks from one shared deployment |
| Hot swapping | Changing the active adapter between requests without reloading the base model |
| Multi LoRA batching | Running requests for different adapters in the same GPU batch as vLLM and TGI do |

### 3.2 Fundamental principles

Merging bakes an adapter permanently into the base weights so the model has one fixed behaviour. Adapter loading keeps the adapter as a separate small file. The base forward pass runs as usual and the adapter adds its low rank correction on top. Switching behaviour then costs a pointer change or a small load instead of a new deployment.

![Merging baking an adapter permanently into base weights compared with adapter loading keeping the adapter separate and swappable at runtime](../images/adapter-loading/1785873513290-596823157.png)

*This comparison is exactly why adapter loading offers more deployment flexibility than the merging approach covered earlier in this course.*

### 3.3 Important components

- The base model loaded once into GPU memory and never modified.
- Adapter checkpoints stored on disk or in object storage and read on demand.
- An adapter registry that maps a tenant or task name to its checkpoint path and base model version.
- A cache of loaded adapters with a limit on how many stay in GPU memory at one time.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Load the base model once when the server starts.
> - A request arrives with a tenant or adapter name.
> - Look up the adapter in the registry and check it was trained on this exact base model.
> - If it is not in memory load it and evict the least recently used adapter when the cache is full.
> - Activate the adapter and run generation.
> - Log the adapter name and version with the response.

### 4.2 Internal processing

Inside each targeted layer the base output W × x is computed as normal. The active adapter then adds (alpha / r) × B × (A × x). With rank 16 the matrices A and B are tiny compared with W so the extra compute per token is small but not zero. That small extra cost is the price of flexibility. It is also why a single fixed model is often merged instead.

![A deployed base model waiting for requests incoming request specifying which adapter to use matching adapter loaded and applied](../images/adapter-loading/1785873515257-395524002.png)

*This flow is exactly how adapter loading lets a single deployment serve many different fine-tuned behaviors on demand.*

### 4.3 Data flow

Adapter loading enables multi tenant serving. One copy of the base weights serves every tenant and each tenant adds only its own adapter file. Memory grows by megabytes per tenant rather than by gigabytes.

![Adapter loading enabling multi-tenant serving with one base model serving many fine-tuned behaviors avoiding a full copy per customer or task](../images/adapter-loading/1785873517079-337688169.png)

*This is exactly why adapter loading is such a valuable technique for efficiently serving many customized behaviors at scale.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A typical setup has one GPU server holding the base model. An adapter store such as S3 holds every trained adapter with its config. A router reads the tenant from each request and asks the server for that adapter by name. The server keeps the most used adapters in GPU memory and older ones in CPU memory or on disk.

![A single deployed base model with multiple adapters available for different tasks correct adapter loaded per request efficient flexible serving](../images/adapter-loading/1785873519665-413451237.png)

*This end-to-end view is exactly how adapter loading fits into building an efficient flexible multi-task serving system.*

### 5.2 Component interaction

- The next lesson covers adapter merging which folds an adapter into the base weights for a single fixed deployment.
- LoRA rank r and alpha and target modules from Module 7 decide how big an adapter is and which layers it changes at load time.
- vLLM and TGI later in this module have built in multi LoRA serving that implements this lesson at production scale.

### 5.3 Scalability considerations

How many adapters one server can hold depends on GPU memory for active adapters and on load time for cold ones. vLLM exposes this through max_loras (adapters usable in one batch) and max_cpu_loras (adapters cached in CPU memory) and max_lora_rank. Fetching an adapter from remote storage on every request is the usual cause of slow first responses.

### 5.4 Where it fits in production

Adapter loading sits in the serving layer between the API gateway and the inference engine. It is the standard pattern when many fine-tunes share one base model. When there is only one fine-tune and the lowest latency matters teams usually merge instead.

---

## 6. Examples

### 6.1 Beginner example

This example runs on a laptop with no download. It builds a tiny random GPT-2 as the base and two fake LoRA adapters that stand in for two trained ones. It then loads both onto one base model and switches between them. LoRA B is normally initialised to zero so the script fills it with random values to make each adapter change the output.

```python
import os

import torch
from peft import LoraConfig, PeftModel, get_peft_model
from transformers import GPT2Config, GPT2LMHeadModel

torch.manual_seed(0)
config = GPT2Config(n_layer=2, n_head=2, n_embd=64, vocab_size=1000, n_positions=128, bos_token_id=0, eos_token_id=0)


def train_fake_adapter(seed, out_dir):
    torch.manual_seed(seed)
    model = get_peft_model(GPT2LMHeadModel(config), LoraConfig(r=8, lora_alpha=16, target_modules=["c_attn"], fan_in_fan_out=True))
    for name, param in model.named_parameters():
        if "lora_B" in name:
            torch.nn.init.normal_(param, std=0.5)
    model.save_pretrained(out_dir)


torch.manual_seed(0)
GPT2LMHeadModel(config).save_pretrained("base-model")
train_fake_adapter(1, "adapters/hr-policy")
train_fake_adapter(2, "adapters/legal-review")

base = GPT2LMHeadModel.from_pretrained("base-model")
model = PeftModel.from_pretrained(base, "adapters/hr-policy", adapter_name="hr")
model.load_adapter("adapters/legal-review", adapter_name="legal")
model.eval()

x = torch.tensor([[11, 42, 7, 99]])
with torch.no_grad():
    with model.disable_adapter():
        base_out = model(x).logits[0, -1, :3]
    model.set_adapter("hr")
    hr_out = model(x).logits[0, -1, :3]
    model.set_adapter("legal")
    legal_out = model(x).logits[0, -1, :3]

print("Loaded adapters:", list(model.peft_config))
print("base :", [round(v, 3) for v in base_out.tolist()])
print("hr   :", [round(v, 3) for v in hr_out.tolist()])
print("legal:", [round(v, 3) for v in legal_out.tolist()])
base_kb = os.path.getsize("base-model/model.safetensors") // 1024
adapter_kb = os.path.getsize("adapters/hr-policy/adapter_model.safetensors") // 1024
print(f"Base weights {base_kb} KB, one adapter {adapter_kb} KB")

```

Output:

```text
Loaded adapters: ['hr', 'legal']
base : [0.23, -0.087, -0.233]
hr   : [-0.267, -0.139, -0.112]
legal: [0.15, 0.07, 0.113]
Base weights 675 KB, one adapter 16 KB
```

Each adapter gives different logits from the same base weights and disable_adapter gives the plain base output. Here one adapter is 16 KB against 675 KB for the base. With a real 8B model the gap is far bigger: tens of MB against about 16 GB.

### 6.2 Intermediate example

In production you rarely call set_adapter yourself. vLLM loads LoRA adapters by name and serves them through its OpenAI compatible API. Start the server with the adapters registered.

```bash
vllm serve meta-llama/Llama-3.1-8B-Instruct \
  --enable-lora \
  --lora-modules hr=./adapters/hr-policy legal=./adapters/legal-review \
  --max-loras 4 \
  --max-lora-rank 16

```

Each adapter now appears as its own model name. A client picks the adapter with the model field.

```python
from openai import OpenAI

client = OpenAI(base_url="http://localhost:8000/v1", api_key="not-needed")

for adapter in ["hr", "legal"]:
    reply = client.chat.completions.create(
        model=adapter,
        messages=[{"role": "user", "content": "How many casual leaves do I get in a year?"}],
        max_tokens=80,
    )
    print(adapter, "->", reply.choices[0].message.content)

```

Requests for hr and legal can share one GPU batch and vLLM applies the right adapter to each sequence. This needs a GPU and the real base model so run it on a GPU machine. The value of --max-lora-rank must be at least the rank used in training or the adapter is rejected.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A legal tech company serves contract review for many law firms. Each firm has a LoRA adapter trained on its own clause library. All adapters share one base model on a small GPU pool. The router reads the firm from the API key and passes the matching adapter name to vLLM. A new firm goes live by uploading an adapter and adding one registry entry with no new deployment.

---

## 7. Code Implementation

### 7.1 Complete implementation

This script is a small adapter server with a least recently used cache. It reuses the base-model and adapters folders created by the 6.1 example so run that first in the same folder. max_loaded is 1 to make eviction visible. A real server would keep several adapters loaded.

```python
from collections import OrderedDict

import torch
from peft import PeftModel
from transformers import GPT2LMHeadModel

ADAPTER_PATHS = {
    "tenant-hr": "adapters/hr-policy",
    "tenant-legal": "adapters/legal-review",
}


class AdapterServer:
    def __init__(self, base_path, max_loaded=1):
        base = GPT2LMHeadModel.from_pretrained(base_path)
        first = next(iter(ADAPTER_PATHS))
        self.model = PeftModel.from_pretrained(base, ADAPTER_PATHS[first], adapter_name=first)
        self.model.eval()
        self.loaded = OrderedDict({first: True})
        self.max_loaded = max_loaded

    def _ensure_loaded(self, tenant):
        if tenant not in ADAPTER_PATHS:
            raise KeyError(f"No adapter registered for {tenant}")
        if tenant in self.loaded:
            self.loaded.move_to_end(tenant)
            return "hit"
        if len(self.loaded) >= self.max_loaded:
            evicted, _ = self.loaded.popitem(last=False)
            self.model.load_adapter(ADAPTER_PATHS[tenant], adapter_name=tenant)
            self.model.set_adapter(tenant)
            self.model.delete_adapter(evicted)
        else:
            self.model.load_adapter(ADAPTER_PATHS[tenant], adapter_name=tenant)
        self.loaded[tenant] = True
        return "miss"

    @torch.no_grad()
    def handle(self, tenant, input_ids):
        status = self._ensure_loaded(tenant)
        self.model.set_adapter(tenant)
        logits = self.model(torch.tensor([input_ids])).logits[0, -1]
        return status, self.model.active_adapter, int(logits.argmax())


server = AdapterServer("base-model", max_loaded=1)
for tenant in ["tenant-hr", "tenant-hr", "tenant-legal", "tenant-hr"]:
    status, active, next_token = server.handle(tenant, [11, 42, 7, 99])
    print(f"{tenant:<13} cache={status:<4} active={active:<13} next_token={next_token}  in_memory={list(server.loaded)}")

try:
    server.handle("tenant-unknown", [1, 2, 3])
except KeyError as err:
    print("Rejected:", err)

```

Output:

```text
tenant-hr     cache=hit  active=tenant-hr     next_token=603  in_memory=['tenant-hr']
tenant-hr     cache=hit  active=tenant-hr     next_token=603  in_memory=['tenant-hr']
tenant-legal  cache=miss active=tenant-legal  next_token=882  in_memory=['tenant-legal']
tenant-hr     cache=miss active=tenant-hr     next_token=603  in_memory=['tenant-hr']
Rejected: 'No adapter registered for tenant-unknown'
```

### 7.2 Code explanation

- ADAPTER_PATHS is the registry. Only tenants listed here can be served. An unknown name is rejected instead of silently falling back to another tenant's adapter.
- PeftModel.from_pretrained wraps the base model with the first adapter. load_adapter adds more adapters by name without touching the base weights.
- _ensure_loaded uses an OrderedDict as an LRU cache. On a miss with a full cache it loads and activates the new adapter and then calls delete_adapter on the oldest one to free its memory.
- set_adapter picks the adapter for the next forward pass and active_adapter confirms it. The next_token values show hr and legal giving different answers from the same base.

### 7.3 Best coding practices

- Check that base_model_name_or_path in adapter_config.json matches the base model you serve. If the shapes match an adapter trained on a different base loads without any error but answer quality collapses.
- Never let the request decide a file path. Map tenant names to paths on the server side.
- Set the active adapter inside the same lock or request scope that runs generation. Two threads changing the active adapter on one shared PEFT model will mix tenants.
- For real traffic use the multi LoRA support in vLLM or TGI instead of a hand written PEFT server because they batch different adapters together.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face PEFT: PeftModel.from_pretrained with load_adapter and set_adapter and delete_adapter and disable_adapter for loading and switching adapters in Python.
- vLLM: --enable-lora and --lora-modules serve many LoRA adapters on one base with mixed batching. Adapters can also be loaded at runtime through the /v1/load_lora_adapter endpoint when VLLM_ALLOW_RUNTIME_LORA_UPDATING is enabled.
- Text Generation Inference (TGI): loads the adapters listed in LORA_ADAPTERS and picks one per request through the adapter_id parameter.
- LoRAX: an open source server from Predibase built specifically for serving many LoRA adapters on one base model.

### 8.2 Frameworks

vLLM and TGI are covered in detail later in this module. Both use specialised GPU kernels so that requests for different adapters can share one batch instead of being served one adapter at a time.

### 8.3 Tools

An adapter registry can be as simple as a database table with tenant name and adapter path and base model version and rank. S3 and the Hugging Face Hub are common places to store adapter folders. MLflow or Weights & Biases can record which training run produced each adapter.

### 8.4 When to use each

Use PEFT directly for experiments and notebooks and low traffic internal tools. Use multi LoRA serving in vLLM or TGI when many tenants send real traffic. Merge the adapter (next lesson) when only one fine-tune will ever be served.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- One copy of the base weights serves many tenants or tasks.
- Adapters are small so storing and versioning and rolling back each one is cheap.
- A new fine-tune can go live by uploading an adapter with no new deployment.

### 9.2 Drawbacks

- Every adapted layer does extra low rank multiplications so latency is slightly higher than with a merged model.
- A cold load adds latency to the first request for a rarely used adapter.
- Multi tenant routing adds risk because a bug can serve one tenant's adapter to another tenant.

### 9.3 Trade-offs

Adapter loading trades a small per token overhead and more operational work for the ability to serve many fine-tunes from one deployment. With one or two fine-tunes merging is usually simpler. With dozens loading is usually the only affordable option.

### 9.4 Common mistakes

- Loading an adapter onto a different base model version from the one it was trained on.
- Setting the serving max rank lower than the adapter rank so the adapter is rejected at load time.
- Fetching adapters from remote storage on every request instead of caching them.
- Changing the active adapter on a shared model from several threads at once.

---

## 10. Best Practices

### 10.1 Industry standards

Version every adapter together with the exact base model it was trained on. Keep adapters in a registry and refer to them by name and version rather than by raw path.

### 10.2 Optimization techniques

Keep hot adapters in GPU memory and warm ones in CPU memory. Preload adapters for the largest tenants at server start so their first request is not a cold load. Where possible train all adapters for one base model with the same rank so the serving max rank stays small.

### 10.3 Performance recommendations

Benchmark throughput and latency with a realistic mix of adapters in each batch and not with one adapter only. Compare against a merged model for the busiest tenant to see what the flexibility actually costs.

---

## 11. Real Company Usage

### 11.1 Microsoft (LoRA paper)

The LoRA paper by Microsoft researchers (2021) pointed out that one shared pretrained model can serve many tasks by swapping only the small A and B matrices. That observation is the basis of adapter loading.

### 11.2 vLLM

The vLLM project documents multi LoRA serving with --enable-lora and per request adapter selection through the model name. It is one of the most widely used open source ways to serve many adapters on one base model.

### 11.3 Hugging Face

Hugging Face PEFT provides load_adapter and set_adapter for switching adapters in Python. Text Generation Inference supports multi LoRA serving where each request names its adapter_id.

### 11.4 Predibase (LoRAX)

Predibase open sourced LoRAX which is a server designed to serve large numbers of fine-tuned LoRA adapters on a single GPU by loading them dynamically.

### 11.5 Amazon

Amazon SageMaker AI documents multi adapter inference where many LoRA adapters are served from one base model endpoint.

### 11.6 Hosted inference providers

Providers such as Fireworks AI and Together AI let customers upload LoRA adapters and run them on shared base models. This is adapter loading offered as a managed service.

### 11.7 Production architecture

A common production layout looks like this. An API gateway authenticates the tenant. A router maps the tenant to an adapter name and version. vLLM or TGI holds the base model and the hot adapters. Adapters live in S3 or on the Hugging Face Hub. Every response is logged with the adapter version used.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Extend the 7.1 adapter server into a small HTTP service that serves two tenants from one base model with an LRU cache and strict tenant checks.

### 12.2 Step-by-step implementation

1. Run the 6.1 example to create base-model and two adapters.
2. Wrap AdapterServer in a FastAPI endpoint that takes a prompt and reads the tenant from an API key header.
3. Add a lock around set_adapter and the forward pass so concurrent requests cannot mix adapters.
4. Raise max_loaded to 2 and log cache hits and misses and load time for each request.
5. Write a test that sends a request for tenant-hr with the tenant-legal key and confirms it is rejected.

### 12.3 Production-ready approach

For production replace the hand written server with vLLM and --enable-lora. Keep your own registry and router in front of it. Check base model versions when an adapter is registered and preload adapters for the busiest tenants.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common bug is a request served with the wrong adapter. It happens when the active adapter is shared state on one model object and two requests change it at the same time. A quieter bug is an adapter trained on a different base model revision. It loads fine but gives poor answers.

### 13.2 Debugging techniques

Log the active adapter name next to each response. Send the same prompt to every adapter and to the base with the adapter disabled and compare the outputs. If an adapter's output equals the base output the adapter was probably not applied.

### 13.3 Monitoring

Track cache hit rate and cold load time per adapter and p95 latency per tenant and the GPU memory used by adapters. A falling hit rate usually means there are more active tenants than cache slots.

### 13.4 Logging

For every request log the tenant and adapter name and adapter version and base model version and whether the adapter was a cache hit. This makes wrong adapter incidents traceable.

### 13.5 Security

Treat each adapter as tenant data. An adapter trained on one client's documents can leak that client's content if it is served to someone else. Enforce the tenant to adapter mapping on the server and never accept a raw adapter path from the client.

### 13.6 Cost optimization

Pack many low traffic tenants onto one base model deployment instead of giving each its own GPU. Merge only the few highest traffic adapters where the per token overhead matters most.

---

## 14. Summary

### 14.1 Key takeaways

- Adapter loading attaches a small trained adapter to a frozen base model at inference time.
- One base model can hold many adapters and switch per request with set_adapter in PEFT or by model name in vLLM.
- It saves memory and deployment cost at the price of a small per token overhead and more routing work.

### 14.2 Important points to remember

- Always match an adapter to the exact base model it was trained on.
- Cache hot adapters and never trust a client supplied adapter path.
- The next lesson covers adapter merging which folds an adapter into the base weights for one fixed deployment.

### 14.3 Quick revision

Adapter loading keeps LoRA adapters separate from a shared frozen base model and activates the right one for each request. It is how one GPU deployment serves many fine-tunes. The next lesson covers adapter merging which makes the opposite trade.

