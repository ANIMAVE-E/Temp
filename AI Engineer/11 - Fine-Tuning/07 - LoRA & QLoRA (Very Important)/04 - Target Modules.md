# Target Modules

*AI Engineer › Fine-Tuning › LoRA & QLoRA (Very Important)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/target-modules

The previous lesson covered alpha the scaling factor that sets how strongly the LoRA update is applied. This lesson covers target modules the setting that decides exactly which layers inside a model receive a LoRA adapter and which stay untouched.

![A full transformer layer with specific sublayers selected LoRA applied only to those sublayers](../images/target-modules/1785862909231-977098796.png)

*This is exactly what target modules means: choosing specific sublayers inside a transformer to receive a LoRA adapter leaving the rest untouched.*

---

## 1. Introduction

### 1.1 What is it?

Target modules are the named layers inside a model that get a LoRA adapter attached. In Hugging Face PEFT you pass them as the target_modules argument of LoraConfig. Every matched layer gets a small trainable pair of matrices A and B. Every other weight in the model stays frozen.

### 1.2 Why does it exist?

LoRA works by wrapping linear layers. A Llama style transformer block has seven of them: q_proj k_proj v_proj and o_proj in attention plus gate_proj up_proj and down_proj in the MLP. You have to tell the library which of these to wrap. The original LoRA paper adapted only the query and value projections to keep the adapter tiny. The later QLoRA paper found that adapting every linear layer was needed to match full fine-tuning quality. So the choice is real and it changes results.

### 1.3 Why should you learn it?

Target modules change the trainable parameter count by roughly five times for the same rank. They also decide whether a fine-tune can learn new behaviour well or only nudge attention patterns. A wrong module name either raises an error or makes LoRA wrap the wrong layers. You will set this value in every LoRA and QLoRA run you ever write.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Renovating only the rooms that actually need updating is more efficient than remodeling an entire house. Choosing target modules works the same way focusing changes only where needed.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A Bengaluru startup fine-tunes an 8B open model on 40000 customer support chats using one 24 GB GPU. Wrapping only q_proj and v_proj trains fast but the model still misses their product terms. Wrapping all seven linear layers adds memory and time. They need a clear way to pick the target set and to check that the names actually exist in the model.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Rank r and alpha from the earlier lessons control how big and how strong each LoRA update is. Target modules control where those updates live. The same r and alpha on a different target set gives a different number of trainable parameters and often a different result.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Target modules | The named layers chosen to receive LoRA adapters passed as target_modules in LoraConfig |
| q_proj k_proj v_proj | Attention projections that turn each token's hidden vector into its query key and value vectors |
| o_proj | The attention output projection that mixes the heads back into one hidden vector |
| gate_proj up_proj down_proj | The three MLP projections in Llama style models where much of the model's stored knowledge lives |
| all-linear | A PEFT shortcut that targets every linear layer except the output head |
| modules_to_save | Layers that are fully trained and saved with the adapter such as embeddings when you add new tokens |

### 3.2 Fundamental principles

Each targeted linear layer of shape d_out by d_in adds r times (d_in plus d_out) trainable parameters. For Llama 2 7B with r equal to 16 the numbers are clear. Targeting q_proj and v_proj gives about 8.4 million trainable parameters. Targeting all four attention projections gives about 16.8 million. Targeting all seven linear layers gives about 40 million which is still only 0.6 percent of the 6.7 billion base weights. More modules means more capacity to adapt at a small extra cost.

![Targeting a few modules like attention query and value compared with targeting all modules across every linear layer](../images/target-modules/1785862911314-711306667.png)

*This comparison is exactly the choice anyone configuring LoRA makes when deciding how broadly to apply adapters.*

### 3.3 Important components

- Attention projections q_proj k_proj v_proj and o_proj which change how tokens attend to each other.
- MLP projections gate_proj up_proj and down_proj which are larger and often matter most for learning new facts or a new style.
- The output head lm_head and the embeddings which are not wrapped by all-linear and are only trained through modules_to_save when really needed.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Load the base model and print it or loop over named_modules to see the real layer names.
> - Pick the layer types to adapt such as q_proj and v_proj or all linear layers.
> - Pass them as target_modules in LoraConfig and call get_peft_model.
> - Call print_trainable_parameters and confirm the count matches your expectation.

### 4.2 Internal processing

get_peft_model walks every module name in the model. If target_modules is a list a name matches when it equals an entry or ends with a dot followed by an entry. So q_proj matches model.layers.0.self_attn.q_proj in every layer. If target_modules is a single string other than all-linear it is treated as a regular expression that must match the full name. Each matched nn.Linear is replaced by a LoRA layer that keeps the original frozen weight and adds the trainable A and B path beside it.

![A transformer layer's sublayers listed specific ones chosen for LoRA only chosen sublayers getting trainable adapters](../images/target-modules/1785862912980-600041251.png)

*This flow is exactly how target module selection happens when configuring a LoRA fine-tuning run.*

### 4.3 Data flow

Layer names are not standard across model families. The same idea has different names in different code bases so a list copied from one model can fail on another.

| Model family | Attention names | MLP names |
|---|---|---|
| Llama Mistral Qwen Gemma | q_proj k_proj v_proj o_proj | gate_proj up_proj down_proj |
| GPT-2 | c_attn (fused q k v) and c_proj | c_fc and c_proj |
| Falcon BLOOM | query_key_value and dense | dense_h_to_4h and dense_4h_to_h |
| BERT RoBERTa | query key value and output.dense | intermediate.dense and output.dense |

![Commonly targeted modules including attention query projection attention value projection and feed-forward projections](../images/target-modules/1785862914779-775819887.png)

*This is exactly the typical starting set used in many practical LoRA configurations.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Inside each transformer block the input passes through the attention projections and then the MLP projections. Targeted layers compute the frozen output plus the scaled B times A update. Untargeted layers compute only the frozen output. The embeddings and the output head stay frozen unless you list them in modules_to_save.

![A full model architecture with target module selection deciding coverage chosen sublayers getting adapters rest staying frozen](../images/target-modules/1785862916760-485019700.png)

*This end-to-end view is exactly how target module choice shapes which parts of a model actually change during LoRA fine-tuning.*

### 5.2 Component interaction

- The next lesson covers dropout which in LoRA is the lora_dropout value applied to the input of every targeted module during training.
- Rank r and alpha from the earlier lessons set the size and strength of the update inside each targeted module.
- Merging adapters later in this module folds the update of each targeted module back into its base weight.

### 5.3 Scalability considerations

Trainable parameters grow linearly with the number of targeted layer types and with depth. The frozen 4-bit or 16-bit base weights dominate memory so even all-linear LoRA adds little to weight memory. The bigger costs are the optimizer state for the new parameters and slightly slower steps because every targeted layer now runs an extra small matrix product.

### 5.4 Where it fits in production

Production fine-tunes usually start with all linear layers for quality and fall back to attention only when memory or adapter size is tight. Teams that serve many adapters on one base model also keep the target set the same across adapters so serving engines can batch them together.

---

## 6. Examples

### 6.1 Beginner example

First see which layers exist. This script builds a tiny randomly initialised Llama style model from a config so nothing is downloaded. It prints every linear layer type and the shapes in the first block.

```python
import torch
from transformers import LlamaConfig, LlamaForCausalLM

torch.manual_seed(0)
config = LlamaConfig(
    vocab_size=1000,
    hidden_size=256,
    intermediate_size=688,
    num_hidden_layers=2,
    num_attention_heads=4,
    num_key_value_heads=4,
)
model = LlamaForCausalLM(config)

linear_names = sorted({
    name.split(".")[-1]
    for name, module in model.named_modules()
    if isinstance(module, torch.nn.Linear)
})
print("Linear layer types:", linear_names)

for name, module in model.named_modules():
    if name.startswith("model.layers.0.") and isinstance(module, torch.nn.Linear):
        print(f"{name:40s} {tuple(module.weight.shape)}")
```

```text
Linear layer types: ['down_proj', 'gate_proj', 'k_proj', 'lm_head', 'o_proj', 'q_proj', 'up_proj', 'v_proj']
model.layers.0.self_attn.q_proj          (256, 256)
model.layers.0.self_attn.k_proj          (256, 256)
model.layers.0.self_attn.v_proj          (256, 256)
model.layers.0.self_attn.o_proj          (256, 256)
model.layers.0.mlp.gate_proj             (688, 256)
model.layers.0.mlp.up_proj               (688, 256)
model.layers.0.mlp.down_proj             (256, 688)
```

Seven layer types repeat in every block plus lm_head at the end. These are the names you can pass as target_modules.

### 6.2 Intermediate example

Now apply LoRA with three common choices and compare the trainable parameter counts. The last part shows what happens when you copy a Falcon style name into a Llama style model.

```python
import torch
from transformers import LlamaConfig, LlamaForCausalLM
from peft import LoraConfig, get_peft_model

def build_model():
    torch.manual_seed(0)
    config = LlamaConfig(
        vocab_size=1000,
        hidden_size=256,
        intermediate_size=688,
        num_hidden_layers=2,
        num_attention_heads=4,
        num_key_value_heads=4,
    )
    return LlamaForCausalLM(config)

def count_trainable(model):
    return sum(p.numel() for p in model.parameters() if p.requires_grad)

choices = {
    "q and v": ["q_proj", "v_proj"],
    "all attention": ["q_proj", "k_proj", "v_proj", "o_proj"],
    "all linear": "all-linear",
}

for label, targets in choices.items():
    model = build_model()
    config = LoraConfig(r=8, lora_alpha=16, lora_dropout=0.05,
                        target_modules=targets, task_type="CAUSAL_LM")
    peft_model = get_peft_model(model, config)
    wrapped = sorted({n.split(".")[-1] for n, m in peft_model.named_modules()
                      if hasattr(m, "lora_A") and len(m.lora_A) > 0})
    print(f"{label:14s} trainable={count_trainable(peft_model):>6} wrapped={wrapped}")

model = build_model()
try:
    get_peft_model(model, LoraConfig(r=8, target_modules=["query_key_value"]))
except ValueError as err:
    print("Wrong names:", str(err).split(". ")[0])
```

```text
q and v        trainable= 16384 wrapped=['q_proj', 'v_proj']
all attention  trainable= 32768 wrapped=['k_proj', 'o_proj', 'q_proj', 'v_proj']
all linear     trainable= 78080 wrapped=['down_proj', 'gate_proj', 'k_proj', 'o_proj', 'q_proj', 'up_proj', 'v_proj']
Wrong names: Target modules {'query_key_value'} not found in the base model
```

All attention doubles the count of q and v and all-linear is almost five times larger because the MLP layers are wide. The wrong name fails loudly which is far better than training nothing.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team fine-tuning an 8B model for Hindi and English support replies starts with target_modules set to all-linear at r 16. Validation loss beats an attention only run so they keep it. When they later need 20 adapters on one server they check that every adapter uses the same target set and rank range so the serving engine can load them side by side.

---

## 7. Code Implementation

### 7.1 Complete implementation

This script is a small reusable helper. It checks requested names against the model before applying LoRA. It can limit LoRA to chosen layers with layers_to_transform. It reports trainable parameters per layer type so you can see where the budget goes.

```python
import torch
from collections import Counter
from transformers import LlamaConfig, LlamaForCausalLM
from peft import LoraConfig, get_peft_model


def build_model():
    torch.manual_seed(0)
    config = LlamaConfig(vocab_size=1000, hidden_size=256, intermediate_size=688,
                         num_hidden_layers=4, num_attention_heads=4, num_key_value_heads=4)
    return LlamaForCausalLM(config)


def linear_suffixes(model):
    return {name.split(".")[-1] for name, module in model.named_modules()
            if isinstance(module, torch.nn.Linear)}


def apply_lora(model, targets, layers=None, r=8):
    missing = set(targets) - linear_suffixes(model)
    if missing:
        raise ValueError(f"Not in this model: {sorted(missing)}")
    config = LoraConfig(r=r, lora_alpha=2 * r, lora_dropout=0.05, target_modules=targets,
                        layers_to_transform=layers, task_type="CAUSAL_LM")
    return get_peft_model(model, config)


def report(peft_model):
    per_type = Counter()
    for name, param in peft_model.named_parameters():
        if param.requires_grad:
            per_type[name.split(".lora_")[0].split(".")[-1]] += param.numel()
    trainable, total = peft_model.get_nb_trainable_parameters()
    print(f"  trainable {trainable} of {total} ({100 * trainable / total:.2f}%)")
    for module_type, count in sorted(per_type.items()):
        print(f"  {module_type:10s} {count}")


if __name__ == "__main__":
    print("Linear layers:", sorted(linear_suffixes(build_model())))

    print("Attention and MLP in every layer")
    report(apply_lora(build_model(), ["q_proj", "k_proj", "v_proj", "o_proj",
                                      "gate_proj", "up_proj", "down_proj"]))

    print("Only q_proj and v_proj in the last two layers")
    report(apply_lora(build_model(), ["q_proj", "v_proj"], layers=[2, 3]))

    try:
        apply_lora(build_model(), ["c_attn"])
    except ValueError as err:
        print("Caught:", err)

```

### 7.2 Code explanation

- linear_suffixes collects the last part of every nn.Linear name such as q_proj or down_proj.
- apply_lora refuses names that are not in the model before PEFT ever runs so a typo fails early with a clear message.
- layers_to_transform limits LoRA to listed block indices. Here only the last two of four blocks are adapted.
- report groups trainable parameters by layer type. The MLP layers hold the most because their shapes are 256 by 688.

### 7.3 Best coding practices

- Read the real names from the loaded model instead of copying a list from a blog post written for another architecture.
- Always call print_trainable_parameters or get_nb_trainable_parameters after get_peft_model and compare it with your own r times (d_in plus d_out) estimate.
- Save the full LoraConfig with the adapter. PEFT writes target_modules into adapter_config.json so the adapter can be loaded correctly later.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face PEFT: target_modules accepts a list a regular expression string or all-linear. exclude_modules layers_to_transform and modules_to_save refine the choice.
- TRL SFTTrainer: takes a peft_config so the same LoraConfig drives supervised fine-tuning.
- Axolotl: lora_target_modules lists names and lora_target_linear set to true targets every linear layer.
- torchtune: lora_attn_modules apply_lora_to_mlp and apply_lora_to_output switch each group on or off in its recipe configs.

### 8.2 Frameworks

Unsloth and LLaMA-Factory wrap the same idea with their own argument names. Whatever the framework the setting ends up as a list of layer names that gets matched against the model.

### 8.3 Tools

print(model) and model.named_modules() show every layer name. peft_model.print_trainable_parameters() confirms what got wrapped. The adapter_config.json file saved with each adapter records the exact target list used.

### 8.4 When to use each

Use q_proj and v_proj when you need the smallest adapter or are reproducing the original LoRA setup. Use all attention projections as a middle ground. Use all-linear for most instruction tuning and domain adaptation work especially with QLoRA. Add modules_to_save for embeddings only when you add new tokens to the tokenizer.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- You choose where the model can change and pay only for those layers.
- Even all-linear LoRA keeps trainable parameters under about one percent of a 7B model.
- The target list is a single readable setting that is easy to record and compare across runs.

### 9.2 Drawbacks

- Attention only targets can underfit tasks that need new knowledge or a new style since the MLP layers stay frozen.
- Layer names differ across architectures so lists do not transfer between model families.
- More targets mean more optimizer memory and slightly slower training and inference before merging.

### 9.3 Trade-offs

Fewer targets give smaller adapters and faster steps. More targets give more capacity and usually better quality for the same rank. Many practitioners find that adding MLP layers helps more than raising the rank on attention only.

### 9.4 Common mistakes

- Copying target_modules from a Llama guide into a GPT-2 or Falcon model.
- Passing a single string like q_proj when you meant a list. A string is a regular expression on the full name so it matches nothing.
- Forgetting modules_to_save for embed_tokens and lm_head after adding new special tokens so their embeddings never train.

---

## 10. Best Practices

### 10.1 Industry standards

The original LoRA paper adapted only the query and value projections. Since the QLoRA paper the common default for open model fine-tuning is every linear layer in attention and MLP. Most recipe configs in PEFT examples Axolotl and torchtune follow this pattern.

### 10.2 Optimization techniques

If memory is tight lower the rank before dropping the MLP layers. Use layers_to_transform to skip early layers only after you have measured that it does not hurt your task.

### 10.3 Performance recommendations

Run a short training job of a few hundred steps with two target sets and compare validation loss before committing GPU hours to a long run.

---

## 11. Real Company Usage

### 11.1 LoRA paper

The 2021 LoRA paper from Microsoft researchers applied LoRA to GPT-3 175B. Under a fixed parameter budget adapting both the query and value projections worked better than putting all the budget on one projection.

### 11.2 QLoRA paper

The 2023 QLoRA paper from the University of Washington reported that applying LoRA to all linear transformer layers was needed to match 16-bit full fine-tuning. Attention only adapters fell short.

### 11.3 Hugging Face PEFT

PEFT added the all-linear option so users do not have to list names by hand. It finds every linear layer and skips the output head. PEFT also keeps a default target list per architecture which is used when you leave target_modules empty for a known model type.

### 11.4 Thinking Machines Lab

The 2025 LoRA Without Regret study from Thinking Machines Lab found that attention only LoRA underperformed while applying LoRA to all layers especially the MLP layers came much closer to full fine-tuning.

### 11.5 torchtune

torchtune the PyTorch fine-tuning library from Meta exposes lora_attn_modules and apply_lora_to_mlp in its Llama LoRA recipe configs. The target set is a visible line in every config file.

### 11.6 Axolotl

Axolotl a widely used open source fine-tuning tool lets users either list lora_target_modules or set lora_target_linear to true to cover every linear layer.

### 11.7 Production architecture

A typical pipeline reads the layer names from the base model and stores the target list in a versioned config. It applies LoRA and checks the trainable count in a test. The target list travels with the adapter in adapter_config.json so the serving side loads it correctly.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small target module explorer for any causal language model config. It lists linear layer types and applies LoRA with several target sets. It prints a comparison table of trainable parameters and catches wrong names before training starts.

### 12.2 Step-by-step implementation

1. Start from tm3 style helpers and build the tiny model from a config so nothing is downloaded.
2. Add a GPT2Config model and note that its names are c_attn c_proj and c_fc.
3. Print a table of trainable parameters for q and v versus all attention versus all-linear for both models.
4. Train each variant for 50 steps on a small text file and compare the final loss.

### 12.3 Production-ready approach

A production version reads the real model from your registry. It validates the target list against named_modules in CI. It saves the LoraConfig next to the adapter and fails the job if the trainable count differs from the expected value by more than a small margin.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The classic bug is a target list for the wrong architecture. PEFT raises an error that the target modules were not found. A subtler bug is passing one string like v_proj. It is treated as a regular expression on the full module name so it matches nothing and also fails. GPT-2 style Conv1D layers need fan_in_fan_out set to true or PEFT warns and sets it for you.

### 13.2 Debugging techniques

Print the trainable parameter count and the wrapped layer names after get_peft_model. If the count is zero or far from your estimate the target list is wrong. Compare it against print(model) output.

### 13.3 Monitoring

Log the trainable parameter count at the start of every run. A sudden change between runs with the same config means the base model or the PEFT version changed how names are matched.

### 13.4 Logging

Log target_modules rank and alpha together with the base model revision for every run. The saved adapter_config.json is the source of truth when someone asks how an adapter was trained.

### 13.5 Security

Load adapters only from trusted sources. An adapter's config decides which layers it changes so a tampered config can alter behaviour you did not expect. Prefer safetensors files for both base and adapter weights.

### 13.6 Cost optimization

Targeting fewer layers lowers optimizer memory and step time. On a 24 GB GPU this can be the difference between a batch size of 2 and 4. Try a lower rank with all-linear before giving up MLP coverage since quality per rupee of GPU time is often better that way.

---

## 14. Summary

### 14.1 Key takeaways

- Target modules are the named layers that receive LoRA adapters through target_modules in LoraConfig.
- Llama style models have q_proj k_proj v_proj o_proj gate_proj up_proj and down_proj in every block.
- Each targeted layer adds r times (d_in plus d_out) trainable parameters.

### 14.2 Important points to remember

- Read layer names from the actual model because they differ across architectures.
- all-linear is the common default today while q_proj and v_proj give the smallest adapter.
- The next lesson covers dropout and how lora_dropout regularises each targeted module.

### 14.3 Quick revision

Target modules decide where LoRA updates live inside a model. Attention only targets give small adapters while all linear layers usually give better quality at a modest cost. Always confirm the names and the trainable count before training. The next lesson covers dropout and how LoRA applies it to each targeted module.

