# Merging Adapters

*AI Engineer › Fine-Tuning › LoRA & QLoRA (Very Important)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/merging-adapters

The previous lesson covered dropout and how LoRA applies it to the input of each targeted module during training. This lesson covers merging adapters the step that folds a trained LoRA update back into the base weights so the model runs as one ordinary checkpoint.

![Frozen base weights with a scaled low rank update added producing a single merged weight matrix](../images/merging-adapters/1785863003863-455280717.png)

*This is exactly what merging adapters does: it adds a trained low rank update directly into the base weights producing one single combined matrix.*

---

## 1. Introduction

### 1.1 What is it?

Merging computes the LoRA update for every targeted layer and adds it to the frozen weight. For a layer with weight W and adapter matrices A and B the merged weight is W plus (alpha divided by r) times B times A. After merging there is no adapter left. The result has exactly the same shape and size as the base model.

### 1.2 Why does it exist?

An unmerged LoRA layer computes two things on every forward pass: the frozen W times x and the small B times A times x path. That extra path costs a little latency per layer. It also means your serving code must understand PEFT. Merging removes both costs because the update is already inside W.

### 1.3 Why should you learn it?

Almost every LoRA project ends with a decision: ship the small adapter on top of a shared base or ship one merged model. You need to know how merging works to do it safely. That includes why merging into a 4-bit base is lossy and how to check that the merged model gives the same answers as base plus adapter.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A cook can add a separate spice mix to every plate at the table or stir it into the curry once in the kitchen. Stirring it in is simpler to serve but you cannot take it out of that pot later. Merging an adapter is stirring the spice into the pot.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team fine-tunes an 8B model for GST invoice questions and serves it with an inference engine that only loads plain Hugging Face checkpoints. They want the lowest latency per request and one model per server. Merging the adapter gives them a standard checkpoint they can deploy and quantize like any other model.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Target modules and dropout decide how the adapter is trained. Merging decides how it is shipped. Because LoRA is a linear change to linear layers the merge is exact in full precision. That is why it is the usual last step before deployment.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Merging | Adding the scaled update (alpha divided by r) times B times A into each targeted base weight |
| Unmerged adapter | The A and B matrices kept separate and applied at runtime on top of the frozen base |
| merge_and_unload | The PEFT method that merges every LoRA layer and returns a plain transformers model |
| unmerge_adapter | The PEFT method that subtracts the update again while the LoRA layers still exist |
| Multi-LoRA serving | Serving many unmerged adapters on one shared base model in the same server |

### 3.2 Fundamental principles

Merging is exact because matrix multiplication distributes over addition. W x plus s B A x equals (W plus s B A) x where s is alpha divided by r. The merged model gives the same outputs up to floating point rounding. The update B A has rank at most r but adding it to W changes every entry of W so the merged weight is a normal dense matrix.

![Unmerged setup keeping base weights and adapter separate at runtime compared with merged setup producing one combined weight matrix](../images/merging-adapters/1785863006295-658938176.png)

*This comparison is exactly the choice between flexibility keeping the adapter separate and simplicity merging it once.*

### 3.3 Important components

- The trained adapter: A and B for each targeted layer plus the r and alpha saved in adapter_config.json.
- The base weights: the exact same base checkpoint and revision the adapter was trained on.
- The merged model: a normal checkpoint with the same parameter count and file size as the base.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Load the base model in 16-bit or 32-bit precision.
> - Load the trained adapter on top of it with PeftModel.from_pretrained.
> - Call merge_and_unload so each W becomes W plus (alpha divided by r) times B times A.
> - Check outputs against base plus adapter and then save the merged model.

### 4.2 Internal processing

For each LoRA layer PEFT computes the delta weight from B A and the scaling. It adds it to the base weight in place. merge_and_unload then replaces every LoRA wrapper with the plain linear layer it was wrapping. The model that comes back is the original transformers class with no PEFT code inside.

![A trained low rank adapter's update computed added to base weights producing a standalone merged model](../images/merging-adapters/1785863008161-299119778.png)

*This flow is exactly how merging turns a separate adapter and base model into one combined deployable model.*

### 4.3 Data flow

Merging trades flexibility for simplicity. A merged model has no extra per layer computation and works with any tool that loads standard checkpoints. It loses cheap adapter swapping and each merged copy is a full sized model on disk.

![Merging trade-offs including faster inference with no extra compute and losing the ability to swap adapters](../images/merging-adapters/1785863009900-826087143.png)

*This is exactly the trade-off to weigh when deciding whether to merge a trained adapter before deployment.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A base checkpoint plus a few megabytes of adapter go through a merge step. The output is a full checkpoint that you can quantize to 8-bit or 4-bit for serving and deploy like any normal fine-tuned model.

![A base model plus adapter going through a merge step producing a single standalone model file deployed normally](../images/merging-adapters/1785863011660-313696243.png)

*This end-to-end view is exactly how merging fits into the path from a trained LoRA adapter to a production-ready model.*

### 5.2 Component interaction

- The next lesson covers quantization basics which you will often apply after merging to shrink the final model.
- Target modules decide which layers have an update to merge. Untargeted layers are copied unchanged.
- Rank and alpha from earlier lessons appear directly in the merge formula through the scaling alpha divided by r.

### 5.3 Scalability considerations

A merged model scales like any other model of the same size. Unmerged adapters scale differently. One base can serve hundreds of adapters with engines such as vLLM or LoRAX that batch requests for different adapters together. That is much cheaper than keeping hundreds of merged full copies.

### 5.4 Where it fits in production

Merge when one fine-tuned model serves all traffic or when your serving stack does not support adapters. Keep adapters unmerged when you serve many customers or tasks on one base or when you plan to keep training the adapter.

---

## 6. Examples

### 6.1 Beginner example

Start with one weight matrix in plain PyTorch. The script computes the output with the separate LoRA path and with the merged weight and checks they match.

```python
import torch

torch.manual_seed(0)
d_out, d_in, r, alpha = 6, 8, 2, 4
W = torch.randn(d_out, d_in)
A = torch.randn(r, d_in) * 0.1
B = torch.randn(d_out, r) * 0.1
scaling = alpha / r

x = torch.randn(3, d_in)
unmerged = x @ W.T + scaling * (x @ A.T @ B.T)

W_merged = W + scaling * (B @ A)
merged = x @ W_merged.T

print("Rank of the update:", torch.linalg.matrix_rank(B @ A).item())
print("Outputs match:", torch.allclose(unmerged, merged, atol=1e-6))
print("Merged shape:", tuple(W_merged.shape))
```

```text
Rank of the update: 2
Outputs match: True
Merged shape: (6, 8)
```

B times A has rank 2 yet the merged weight is an ordinary 6 by 8 matrix. One matrix product now does the work of three.

### 6.2 Intermediate example

Now do the same with PEFT on a tiny Llama style model built from a config. init_lora_weights set to False gives B nonzero values so the adapter actually changes the outputs. Real training does the same.

```python
import torch
from transformers import LlamaConfig, LlamaForCausalLM
from peft import LoraConfig, get_peft_model

torch.manual_seed(0)
config = LlamaConfig(vocab_size=1000, hidden_size=256, intermediate_size=688,
                     num_hidden_layers=2, num_attention_heads=4, num_key_value_heads=4)
base = LlamaForCausalLM(config)
lora = LoraConfig(r=8, lora_alpha=16, target_modules="all-linear",
                  init_lora_weights=False, task_type="CAUSAL_LM")
model = get_peft_model(base, lora).eval()

ids = torch.randint(0, 1000, (1, 12))
with torch.no_grad():
    before = model(ids).logits
    merged = model.merge_and_unload()
    after = merged(ids).logits

lora_layers = sum(1 for m in merged.modules() if hasattr(m, "lora_A"))
print("Type after merge:", type(merged).__name__)
print("LoRA layers left:", lora_layers)
print("Same outputs:", torch.allclose(before, after, atol=1e-4))
print("Parameters:", sum(p.numel() for p in merged.parameters()))
```

```text
Type after merge: LlamaForCausalLM
LoRA layers left: 0
Same outputs: True
Parameters: 2094336
```

After merge_and_unload the object is a plain LlamaForCausalLM with no LoRA layers and the same parameter count as the base. Outputs are unchanged.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team fine-tunes Llama 3 8B with QLoRA on a 24 GB GPU. For deployment they reload the base in bfloat16 on a larger machine and load the adapter. They merge and compare answers on 200 validation prompts. Then they save the merged model and quantize it for their serving engine. They keep the 80 MB adapter in their model registry so they can continue training or rebuild the merge later.

---

## 7. Code Implementation

### 7.1 Complete implementation

This script runs the real workflow end to end on a tiny model. It saves a base model and trains an adapter for a few steps. It merges the adapter and saves the merged model. It reloads the merged model as a plain checkpoint and checks that it matches base plus adapter.

```python
import os
import tempfile
import torch
from transformers import AutoModelForCausalLM, LlamaConfig, LlamaForCausalLM
from peft import LoraConfig, PeftModel, get_peft_model


def folder_mb(path):
    total = sum(os.path.getsize(os.path.join(root, f))
                for root, _, files in os.walk(path) for f in files)
    return total / 1e6


def train_adapter(base_dir, adapter_dir, steps=20):
    model = AutoModelForCausalLM.from_pretrained(base_dir)
    config = LoraConfig(r=8, lora_alpha=16, target_modules="all-linear", task_type="CAUSAL_LM")
    model = get_peft_model(model, config)
    optimizer = torch.optim.AdamW(model.parameters(), lr=1e-3)
    data = torch.randint(0, 1000, (4, 16))
    for _ in range(steps):
        loss = model(input_ids=data, labels=data).loss
        loss.backward()
        optimizer.step()
        optimizer.zero_grad()
    model.save_pretrained(adapter_dir)
    return data


def merge(base_dir, adapter_dir, out_dir):
    base = AutoModelForCausalLM.from_pretrained(base_dir)
    model = PeftModel.from_pretrained(base, adapter_dir)
    model.eval()
    merged = model.merge_and_unload()
    merged.save_pretrained(out_dir)
    return model


if __name__ == "__main__":
    torch.manual_seed(0)
    work = tempfile.mkdtemp()
    base_dir, adapter_dir, out_dir = (os.path.join(work, n) for n in ("base", "adapter", "merged"))
    config = LlamaConfig(vocab_size=1000, hidden_size=256, intermediate_size=688,
                         num_hidden_layers=2, num_attention_heads=4, num_key_value_heads=4)
    LlamaForCausalLM(config).save_pretrained(base_dir)

    data = train_adapter(base_dir, adapter_dir)

    base = AutoModelForCausalLM.from_pretrained(base_dir).eval()
    with_adapter = PeftModel.from_pretrained(base, adapter_dir).eval()
    with torch.no_grad():
        expected = with_adapter(data).logits

    merge(base_dir, adapter_dir, out_dir)
    reloaded = AutoModelForCausalLM.from_pretrained(out_dir).eval()
    with torch.no_grad():
        got = reloaded(data).logits

    print(f"Base folder    {folder_mb(base_dir):.2f} MB")
    print(f"Adapter folder {folder_mb(adapter_dir):.2f} MB")
    print(f"Merged folder  {folder_mb(out_dir):.2f} MB")
    print("Merged model matches base plus adapter:", torch.allclose(expected, got, atol=1e-4))
```

```text
Base folder    8.38 MB
Adapter folder 0.32 MB
Merged folder  8.38 MB
Merged model matches base plus adapter: True
```

### 7.2 Code explanation

- train_adapter trains a LoRA adapter on all linear layers for 20 steps and saves only A and B with its config.
- merge loads the base and the adapter with PeftModel.from_pretrained calls merge_and_unload and saves a normal checkpoint.
- The adapter folder is about 0.3 MB while the merged folder is the full 8.4 MB. That ratio is what you trade when you merge.
- The final check reloads the merged folder with AutoModelForCausalLM. No PEFT is needed and the logits match base plus adapter.

### 7.3 Best coding practices

- Merge into a 16-bit or 32-bit base. Merging into 4-bit weights adds rounding error because the merged weight has to be quantized again.
- Always compare merged outputs against base plus adapter on real prompts before replacing the old model.
- Keep the adapter file and the exact base revision. The merged model alone cannot be split back into base and adapter.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face PEFT: merge_and_unload merge_adapter unmerge_adapter and add_weighted_adapter for combining several LoRA adapters.
- mergekit: an open source toolkit for merging whole models and adapters with methods such as linear TIES and DARE.
- vLLM and LoRAX: serving engines that run many unmerged LoRA adapters on one base model.

### 8.2 Frameworks

Fine-tuning tools such as Axolotl Unsloth and LLaMA-Factory include a merge or export step. It loads the base in higher precision applies the adapter and writes a standard checkpoint.

### 8.3 Tools

A short evaluation script that runs the same prompts through base plus adapter and through the merged model is the best tool here. Check the logits or the generated text match before you ship.

### 8.4 When to use each

Use merge_and_unload for a single deployed model. Use merge_adapter and unmerge_adapter when you want speed during evaluation but still need the adapter later. Use multi-LoRA serving when many adapters share one base. Use add_weighted_adapter or mergekit when you want to combine several adapters into one.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- No extra compute at inference since every layer is a single matrix product again.
- The merged model works with any tool that loads standard checkpoints and can be quantized or converted like any model.
- The merge is mathematically exact in full precision.

### 9.2 Drawbacks

- You lose cheap adapter swapping. Each merged task is a full sized copy on disk and in GPU memory.
- Merging into a quantized base is lossy and needs care.
- Two adapters merged into one model can interfere with each other since both change the same weights.

### 9.3 Trade-offs

Merged models are simple and fast for one task. Unmerged adapters are flexible and cheap when you have many tasks. Pick based on how many fine-tuned variants you need to serve at once.

### 9.4 Common mistakes

- Merging into a different base model version than the one used in training. The math still runs but the result is wrong.
- Merging directly into a 4-bit quantized model and then wondering why quality dropped.
- Deleting the adapter after merging so you cannot retrain or rebuild.

---

## 10. Best Practices

### 10.1 Industry standards

Teams keep three things in the registry: the base model ID with its revision the adapter folder and the merged checkpoint with a note of which two produced it.

### 10.2 Optimization techniques

For QLoRA adapters reload the base in bfloat16 or float16 before merging. Quantize the merged model again afterwards if needed. Do not merge into the NF4 weights you trained on.

### 10.3 Performance recommendations

Benchmark the unmerged and merged model in your actual serving engine. The latency gain from merging is often small on a single request but it adds up under heavy traffic.

---

## 11. Real Company Usage

### 11.1 Hugging Face PEFT

PEFT documents merge_and_unload as the standard way to turn a LoRA model into a standalone model and add_weighted_adapter for combining several adapters.

### 11.2 LoRA paper

The 2021 LoRA paper from Microsoft researchers pointed out that LoRA adds no inference latency because the update can be merged into W. Switching tasks only needs subtracting one B A and adding another.

### 11.3 vLLM

vLLM supports serving many LoRA adapters on one base model so requests for different adapters run in the same batch without merging.

### 11.4 LoRAX

LoRAX from Predibase is an open source server built to serve many fine-tuned LoRA adapters on one GPU by loading them on demand.

### 11.5 mergekit

mergekit is a widely used open source toolkit for merging models. It is behind many merged models published on the Hugging Face Hub.

### 11.6 Unsloth

Unsloth provides save options for both LoRA adapters and merged 16-bit models plus export to GGUF for llama.cpp.

### 11.7 Production architecture

A typical pipeline trains the adapter and evaluates it. It merges into a 16-bit base and checks that outputs match. It then quantizes for serving and runs the evaluation again. Every artifact is versioned so any deployed model can be traced back to its base and adapter.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a merge and verify tool. It takes a base model folder and an adapter folder. It merges them and saves the result. It prints a pass or fail report comparing outputs.

### 12.2 Step-by-step implementation

1. Reuse merge from section 7 and add command line arguments for the base adapter and output folders.
2. Run 20 fixed prompts through base plus adapter and through the merged model and compare logits.
3. Print the adapter size merged size and maximum logit difference.
4. Fail with a nonzero exit code if the difference is above a threshold so CI can catch a bad merge.

### 12.3 Production-ready approach

A production version records the base model revision and adapter version in the merged model card. It evaluates the merged and quantized model on a held out set. It only promotes the model if scores stay within an agreed margin of the unmerged adapter.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is loading the base in 4-bit for merging because that is how it was loaded for QLoRA training. The merged weights then pick up extra rounding error. Another is merging an adapter trained on one base revision into a newer revision of the same model.

### 13.2 Debugging techniques

If the merged model behaves differently compare logits layer by layer on a few inputs. Check that the base revision dtype and adapter version match the training run. Check that no adapter was merged twice.

### 13.3 Monitoring

Track evaluation scores of the merged and quantized model separately from the unmerged adapter so you can see how much each step costs in quality.

### 13.4 Logging

Log the base model ID and revision the adapter path the precision used for merging and a hash of the merged files.

### 13.5 Security

Load adapters and base models only from trusted sources and prefer safetensors files. A merged model contains everything the adapter learned so protect it like the training data it came from.

### 13.6 Cost optimization

Merged models cost the same to serve as the base. If you have many fine-tuned variants unmerged multi-LoRA serving on one base is usually much cheaper than one GPU per merged model.

---

## 14. Summary

### 14.1 Key takeaways

- Merging sets each targeted weight to W plus (alpha divided by r) times B times A.
- merge_and_unload in PEFT returns a plain model with no adapter layers and the same size as the base.
- Merging is exact in full precision and removes the per layer adapter overhead.

### 14.2 Important points to remember

- Merge into a 16-bit base not into 4-bit weights and verify outputs before shipping.
- Keep the adapter and the exact base revision after merging.
- The next lesson covers quantization basics reducing numeric precision to save memory.

### 14.3 Quick revision

Merging adapters folds the LoRA update into the base weights so the model runs as one standard checkpoint with no extra cost per layer. It is exact in full precision but you lose cheap adapter swapping. Merge into a higher precision base and keep the adapter. The next lesson covers quantization basics reducing numeric precision to save memory.

