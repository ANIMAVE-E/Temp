# Adapter Merging

*AI Engineer › Fine-Tuning › Inference & Serving* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/adapter-merging

The previous lesson covered adapter loading where an adapter is attached to the base model at runtime and can be swapped. This lesson looks at adapter merging from a deployment point of view. You fold a trained adapter into the base weights once and ship a single standalone model as the final packaging step before production serving.

![A trained adapter plus base model combined into a single export step producing a standalone model file ready for simple deployment](../images/adapter-merging/1785873616564-301834867.png)

*This is exactly what adapter merging for deployment does: it combines a trained adapter and base model into one standalone file ready for simple straightforward deployment.*

---

## 1. Introduction

### 1.1 What is it?

Adapter merging in a deployment context folds a trained LoRA adapter into the base model weights and saves the result as one ordinary model. After the merge there is no adapter file and no PEFT wrapper. Any serving engine that can load the base architecture can load the merged model.

For every layer the adapter touched the merge computes one new weight matrix. If the base weight is W and the adapter learned two small matrices A and B with rank r and scaling alpha then the merged weight is W + (alpha / r) × B × A. The shape of W does not change so the merged model has exactly as many parameters as the base model.

### 1.2 Why does it exist?

An unmerged adapter adds two extra small matrix multiplications to every adapted layer on every forward pass. It also needs PEFT or an engine with LoRA support at serving time. When one fixed behaviour is all you serve this extra work buys you nothing. Merging removes it and leaves you with a plain checkpoint that is simpler to deploy and slightly faster to run.

### 1.3 Why should you learn it?

Most open model fine-tuning projects end with this step. The LoRA paper itself points out that merging gives zero extra inference latency. Knowing how to merge correctly and how to verify the merged model is what turns a training run into something you can hand to vLLM TGI or a conversion tool in the next lessons.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Assembling a modular piece of furniture permanently with glue once you know you will never need to reconfigure it is simpler than keeping every joint adjustable. Merging an adapter for deployment works the same way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team deploying one fixed well-tested fine-tuned behavior at large scale wants the simplest fastest possible serving setup that merging the adapter into the base model provides.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Adapter loading covered in the previous lesson prioritizes flexibility. This lesson's merging step instead prioritizes simplicity and speed once flexibility is no longer needed for a specific deployment.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Export step | The process of producing a final deployable model artifact |
| Standalone model | A model with no separate adapter dependency ready to deploy directly |
| Fixed deployment | A serving setup dedicated to one specific unchanging fine-tuned behavior |

### 3.2 Fundamental principles

Adapter loading is flexible and swappable with a small runtime overhead. Adapter merging for deployment is fixed and simple with no overhead. The maths is exact: for an input x the unmerged layer computes W x + (alpha / r) × B (A x) and the merged layer computes (W + (alpha / r) × B A) x. Matrix multiplication distributes over addition so both give the same answer up to floating point rounding.

![Adapter loading being flexible and swappable with some runtime overhead compared with adapter merging for deployment being fixed simple and overhead-free](../images/adapter-merging/1785873618416-900695061.png)

*This comparison is exactly the choice a team makes when deciding how to package a trained adapter for its actual production use case.*

### 3.3 Important components

- The export step covered in this lesson as the process producing the final deployable artifact.
- The standalone model covered here as the output of that export step.
- Fixed deployment covered here as the deployment style this approach best suits.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Start with a trained adapter ready for production.
> - Run a merge and export step once.
> - Produce a single standalone model artifact.
> - Deploy that artifact using standard serving infrastructure.

### 4.2 Internal processing

Inside PEFT the call merge_and_unload walks every module that has a LoRA layer. For each one it computes the delta (alpha / r) × B × A in the weight's dtype adds it to the base weight in place and then replaces the LoRA wrapper with the original plain linear layer. The A and B matrices are thrown away. What remains is a normal transformers model that you save with save_pretrained.

![A trained adapter running through a merge and export step once producing a single standalone model artifact deployed using standard serving infrastructure](../images/adapter-merging/1785873620894-834127843.png)

*This flow is exactly how a trained adapter becomes a simple production-ready model file.*

### 4.3 Data flow

Merging for deployment makes sense when you serve one fixed behaviour at scale and never need to swap adapters per request. If one GPU must serve ten customers each with their own adapter keep them unmerged and use multi LoRA serving instead.

![Merging for deployment making sense when serving one fixed behavior at scale and there is no need to swap adapters per request](../images/adapter-merging/1785873622484-366802983.png)

*This is exactly the deployment scenario where merging offers a clear meaningful advantage over keeping adapters loaded separately.*

### 4.4 The quantised base trap

Many adapters are trained with QLoRA on a 4 bit base model. You cannot cleanly add a bf16 delta to 4 bit weights. PEFT will dequantise and requantise which adds rounding error to every merged layer. The safe recipe is to reload the base model in bf16 or fp16 merge the adapter into that full precision copy and only then quantise the merged model if you need a smaller file. You need enough RAM or VRAM to hold the full precision model during this step.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A fine-tuning pipeline's output has an adapter merging step run before deployment producing a standalone model pushed to production serving achieving simple fast inference with no adapter overhead.

![A fine-tuning pipeline output with adapter merging run before deployment standalone model pushed to production serving simple fast inference](../images/adapter-merging/1785873623975-272384382.png)

*This end-to-end view is exactly how adapter merging fits as a final packaging step before a model reaches production serving infrastructure.*

### 5.2 Component interaction

- The next lesson covers model export where the merged checkpoint is converted into a target serving format.
- Adapter loading from the previous lesson is the flexible alternative when several adapters share one base model.
- Merging adapters from Module 7 (LoRA and QLoRA) explains the same low rank maths in more depth.

### 5.3 Scalability considerations

A merged standalone model scales using exactly the same infrastructure as any other deployed model since it carries no adapter-specific runtime requirements.

### 5.4 Where it fits in production

Production teams merge adapters for deployment whenever a fine-tuned behavior is finalized and does not need further runtime flexibility.

---

## 6. Examples

### 6.1 Beginner example

This NumPy example builds one layer by hand. It checks that the unmerged and merged forms give the same output and shows that the merged layer has the same size as the base layer.

```python
import numpy as np

rng = np.random.default_rng(0)
d, r, alpha = 6, 2, 4
scaling = alpha / r

W = rng.normal(size=(d, d))
A = rng.normal(size=(r, d))
B = rng.normal(size=(d, r))
x = rng.normal(size=(d,))

unmerged = W @ x + scaling * (B @ (A @ x))

W_merged = W + scaling * (B @ A)
merged = W_merged @ x

print("Outputs match:", np.allclose(unmerged, merged))
print("Params in base layer:", W.size)
print("Params in LoRA (A + B):", A.size + B.size)
print("Params after merge:", W_merged.size)
```

Output:

```text
Outputs match: True
Params in base layer: 36
Params in LoRA (A + B): 24
Params after merge: 36
```

The adapter had 24 trainable numbers. After the merge they disappear into the 36 base numbers and the layer is no bigger than before.

### 6.2 Intermediate example

This example uses real PEFT on a tiny randomly initialised GPT-2 so it runs on a laptop without downloading anything. LoRA B is normally initialised to zero so we fill it with small random values to make the adapter actually change the output.

```python
import torch
from transformers import GPT2Config, GPT2LMHeadModel
from peft import LoraConfig, get_peft_model

torch.manual_seed(0)
config = GPT2Config(n_layer=2, n_head=2, n_embd=64, vocab_size=1000, n_positions=128, bos_token_id=0, eos_token_id=0)
base = GPT2LMHeadModel(config).eval()

lora_config = LoraConfig(r=8, lora_alpha=16, target_modules=["c_attn"], fan_in_fan_out=True)
model = get_peft_model(base, lora_config)

for name, param in model.named_parameters():
    if "lora_B" in name:
        torch.nn.init.normal_(param, std=0.02)

input_ids = torch.randint(0, 1000, (1, 12))
with torch.no_grad():
    before = model(input_ids).logits

merged = model.merge_and_unload()
with torch.no_grad():
    after = merged(input_ids).logits

print("Type after merge:", type(merged).__name__)
print("LoRA layers left:", sum("lora" in n for n, _ in merged.named_parameters()))
print("Outputs match:", torch.allclose(before, after, atol=1e-5))

merged.save_pretrained("merged-model")
print("Saved files:", sorted(__import__("os").listdir("merged-model")))
```

Output:

```text
Type after merge: GPT2LMHeadModel
LoRA layers left: 0
Outputs match: True
Saved files: ['config.json', 'generation_config.json', 'model.safetensors']
```

The merged object is a plain GPT2LMHeadModel with no LoRA parameters and its logits match the adapter version. This comparison is the check you should always run before shipping a merged model.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A production team merges their final well-tested adapter into the base model before deployment simplifying their serving stack and eliminating any adapter-related runtime overhead.

---

## 7. Code Implementation

### 7.1 Complete implementation

This is the script a team actually runs after training. It loads the base model in bf16 attaches the saved adapter merges it and writes a standalone folder with the tokenizer. It needs the model weights so run it on a machine with access to the base model.

```python
import torch
from transformers import AutoModelForCausalLM, AutoTokenizer
from peft import PeftModel

BASE_ID = "meta-llama/Llama-3.1-8B-Instruct"
ADAPTER_DIR = "outputs/support-bot-lora"
OUT_DIR = "exports/support-bot-merged"

base = AutoModelForCausalLM.from_pretrained(BASE_ID, dtype=torch.bfloat16)
model = PeftModel.from_pretrained(base, ADAPTER_DIR)
merged = model.merge_and_unload()

merged.save_pretrained(OUT_DIR)
AutoTokenizer.from_pretrained(BASE_ID).save_pretrained(OUT_DIR)
print("Merged model written to", OUT_DIR)
```

### 7.2 Code explanation

- The base model is loaded in bf16 and not in 4 bit even if the adapter was trained with QLoRA. This keeps the merge exact.
- PeftModel.from_pretrained reads adapter_config.json and the adapter weights from the training output folder.
- merge_and_unload folds every LoRA delta into its base weight and returns a plain transformers model.
- save_pretrained writes safetensors files and config.json. The tokenizer is saved next to it so the folder is self contained.
- In transformers 5 the argument is dtype. Older tutorials use torch_dtype which is the deprecated name.

### 7.3 Best coding practices

- Use PEFT merge_and_unload rather than a manual implementation for real deployment.
- Merge into a full precision base and never into a 4 bit quantised base.
- Keep the original unmerged adapter in storage in case you need flexibility again.
- Compare logits of the adapter model and the merged model on a few fixed prompts before you ship.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face PEFT provides merge_and_unload to bake an adapter in. It also has merge_adapter and unmerge_adapter for a reversible temporary merge.
- mergekit combines several full models or fine-tunes into one. That is model merging which is a different task from folding a single adapter into its own base.
- Conversion tools such as llama.cpp convert scripts and engine builders take the merged checkpoint as input for the next lesson's export step.

### 8.2 Frameworks

Unsloth Axolotl and LLaMA-Factory from Module 16 all have a merge or export command that wraps the same PEFT merge.

### 8.3 Tools

A small evaluation script that runs the same prompts through the adapter model and the merged model is the main validation tool. Greedy decoding should produce the same text.

### 8.4 When to use each

Merge for deployment when serving one finalized fixed fine-tuned behavior and keep adapters loaded separately when multiple tasks need to share one base model.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A merged exported model removes all adapter-related runtime overhead.
- It can be deployed using standard well-understood model serving infrastructure.

### 9.2 Drawbacks

- A merged model loses the ability to swap in a different adapter for a different task.
- Deploying ten merged models for ten tasks stores ten full copies of the base weights instead of one base and ten small adapters.
- The merge needs enough memory to hold the base model in full precision.

### 9.3 Trade-offs

Merging for deployment trades runtime flexibility for simpler faster serving of one fixed finalized behavior.

### 9.4 Common mistakes

- Merging into a 4 bit QLoRA base and getting a slightly worse model.
- Discarding the original adapter after merging and losing future flexibility.
- Forgetting to save the tokenizer and chat template next to the merged weights.
- Merging when several tasks actually need to share one base model with swappable adapters.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice keeps the original unmerged adapter saved even after producing a merged exported deployment artifact.

### 10.2 Optimization techniques

Merge and export only once a fine-tuned behavior is genuinely finalized and unlikely to need further adjustment.

### 10.3 Performance recommendations

Benchmark merged versus adapter-loaded inference speed to confirm the expected performance benefit for a specific deployment.

---

## 11. Real Company Usage

### 11.1 Microsoft (the LoRA paper)

LoRA was introduced by researchers at Microsoft in 2021. The paper states that the learned matrices can be merged into the frozen weights so a deployed model has no extra inference latency. That property is the whole reason this step exists.

### 11.2 Hugging Face

The PEFT library documents merge_and_unload as the way to turn an adapter model into a standalone model. Many fine-tuned models on the Hugging Face Hub are published as merged checkpoints for exactly this reason.

### 11.3 Google

Google's public Gemma fine-tuning guides train a QLoRA adapter and then show merging it with the base model before saving the final model.

### 11.4 Amazon

Public AWS examples for fine-tuning open models on SageMaker merge the LoRA weights into the base model before deploying it on a serving container.

### 11.5 OpenAI

OpenAI's hosted fine-tuning hides this step entirely. You get back a model name and never handle adapters or merged files yourself. Merging is a concern when you own the weights.

### 11.6 Production architecture

A typical production pipeline merges and exports adapters as a final packaging step before a fine-tuned model reaches production deployment.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool that merges a toy adapter into base weights and exports the result as a simulated standalone model.

### 12.2 Step-by-step implementation

1. Implement the merge and export functions.
2. Test with several toy adapter and base weight combinations.
3. Verify the exported result matches expectations for a simple case.
4. Consider how this would scale to a real model deployment pipeline.

### 12.3 Production-ready approach

A production-ready approach uses an established library's merge and export function keeps the unmerged adapter as a backup and validates the exported model against its unmerged counterpart.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is merging with the wrong adapter version so the exported model does not reflect the intended fine-tune. Another is a tokenizer mismatch when training added new special tokens. In that case the embedding matrix was resized during training and the merged model must use the tokenizer saved with the adapter.

### 13.2 Debugging techniques

When a merged exported model behaves unexpectedly verify the exact adapter version and configuration used during the merge step.

### 13.3 Monitoring

Compare merged and unmerged model outputs on a validation set to confirm they match before deploying the merged exported version.

### 13.4 Logging

Log the exact adapter version and merge configuration used whenever a model is exported for deployment.

### 13.5 Security

Store both the unmerged adapter and the merged exported model securely since either could reveal details about the fine-tuning data.

### 13.6 Cost optimization

A merged model removes the extra adapter matmuls on every layer which slightly lowers latency and cost at high volume. When you serve many tasks the opposite holds: one shared base with many small adapters costs far less GPU memory than many merged copies.

---

## 14. Summary

### 14.1 Key takeaways

- Adapter merging for deployment combines a trained adapter into a single standalone model artifact.
- It removes runtime adapter overhead simplifying and speeding up production serving.
- It trades away the flexibility adapter loading provides for switching between tasks.

### 14.2 Important points to remember

- Keep the unmerged adapter saved even after exporting a merged model.
- Validate merged and unmerged outputs match before deploying.
- The next lesson covers model export preparing a model file for a target serving format.

### 14.3 Quick revision

Adapter merging for deployment combines a trained adapter into a single standalone model artifact removing runtime overhead for simpler faster production serving. The next lesson covers model export preparing a model file for a target serving format.

