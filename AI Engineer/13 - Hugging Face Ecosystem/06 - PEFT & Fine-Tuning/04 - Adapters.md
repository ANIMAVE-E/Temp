# Adapters

*AI Engineer › Hugging Face Ecosystem › PEFT & Fine-Tuning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/huggingface/adapters

This module covers PEFT or parameter-efficient fine-tuning which adapts a large model without retraining all of its weights. This lesson covers adapters. An adapter is a small trainable module inserted inside each layer of a frozen pre-trained model so that only the adapter learns the new task.

![A large frozen pre-trained model adapters inserting small trainable modules between its frozen layers resulting in model learns a new task by training only those small modules](../images/adapters/1785945086297-374990402.png)

*This is exactly what adapters do: inserting small trainable modules into a large otherwise frozen model letting it learn a new task efficiently.*

---

## 1. Introduction

### 1.1 What is it?

An adapter is a tiny bottleneck network placed inside each transformer layer. It first projects the hidden vector down to a small size such as 64 then applies a nonlinearity and then projects it back up to the original size. Its output is added back to its input through a residual connection. During training the original model weights stay frozen and only the adapters and the task head learn. The idea comes from the 2019 paper Parameter-Efficient Transfer Learning for NLP by Houlsby and colleagues at Google.

### 1.2 Why does it exist?

Fully fine-tuning a model means updating and storing every weight for every task. For a 7B model that is about 14 GB per task in bfloat16 plus optimizer memory during training. Houlsby and colleagues showed that adapters came within about 0.4 percent of full fine-tuning on the GLUE benchmark while adding only about 3.6 percent new parameters per task. One shared base model plus a few megabytes per task is far cheaper to train store and serve.

### 1.3 Why should you learn it?

Adapters were the first popular PEFT method and many later ideas build on them. LoRA is often described as a low rank adapter and the PEFT library itself calls every saved set of task weights an adapter. Understanding the original bottleneck design helps you compare methods and pick the right one for latency memory and multi task needs.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a big Mumbai office building with a fixed layout. Instead of rebuilding floors for every new tenant the owner adds small removable partitions on each floor. Each tenant gets their own set of partitions while the building stays the same. Adapters are those partitions. The frozen model is the building.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A support team needed one language model to handle five tasks such as refund requests delivery complaints and KYC questions. Five fully fine-tuned copies of a 7B model would need about 70 GB of storage and five GPUs to serve. Five adapters of a few megabytes each on one shared base model fit on a single GPU and were swapped per request.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Full fine-tuning gives the best accuracy for a single task but it does not scale to many tasks. Adapters keep the pre-trained knowledge untouched which also avoids catastrophic forgetting. They make one base model serve many tasks with a small file per task.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Adapter module | A small trainable bottleneck block inserted inside each transformer layer |
| Bottleneck size | The small inner width of the adapter such as 16 or 64 which controls its parameter count |
| Down projection | A linear layer that maps the hidden size such as 768 down to the bottleneck size |
| Up projection | A linear layer that maps the bottleneck back to the hidden size and is often initialised to zero |
| Residual connection | Adding the adapter output to its input so a fresh adapter starts as an identity function |
| Frozen base model | The pre-trained model whose original weights never change during adapter training |
| Adapter swapping | Switching which trained adapter is active to change the task without reloading the base |

### 3.2 Fundamental principles

LoRA adds a low rank update in parallel with existing weight matrices such as the query and value projections. Because it is a parallel linear update it can be merged into the original weights after training and adds no extra latency. A bottleneck adapter is a new module placed in series after a sublayer. It has a nonlinearity inside so it cannot be merged and it adds a small amount of extra compute at inference time.

| Aspect | Bottleneck adapter | LoRA |
|---|---|---|
| Where it sits | In series after attention or feed forward output | In parallel with chosen weight matrices |
| Nonlinearity | Yes | No |
| Merge into base after training | Not possible | Possible with merge_and_unload |
| Extra inference latency | Small but always present | None after merging |
| Typical trainable share | About 0.5 to 4 percent | About 0.1 to 1 percent |
| Main library | adapters from AdapterHub | Hugging Face PEFT |

![LoRA covered earlier adding small trainable matrices alongside existing weights compared with adapters inserting entirely new small trainable modules between existing layers](../images/adapters/1785945088482-228593039.png)

*This comparison shows exactly how adapters structurally differ from LoRA even though both share the same broader parameter-efficient fine-tuning goal.*

### 3.3 Important components

- Down projection that shrinks the hidden vector to the bottleneck size.
- Nonlinearity such as GELU or ReLU between the two projections.
- Up projection that restores the hidden size and starts at zero so training begins from the original model.
- Residual connection that adds the adapter output back to its input.
- Placement which is after the attention and feed forward sublayers in the Houlsby design or only after the feed forward sublayer in the lighter Pfeiffer design.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Take a large frozen pre-trained model.
> - Insert small adapter modules between its existing layers.
> - Train only those adapter modules keeping everything else frozen.
> - The model learns a new task using dramatically fewer trainable parameters.

### 4.2 Internal processing

Inside a transformer layer the hidden vector h of size 768 leaves the feed forward sublayer. The adapter computes h + W_up(GELU(W_down h)). W_down has shape 64 by 768 and W_up has shape 768 by 64. With W_up set to zero at the start the adapter outputs exactly h so the model behaves like the original. As training updates only W_down and W_up the adapter learns a small task specific correction that is added to every token's hidden vector.

![Taking a large frozen pre-trained model inserting small adapter modules between its existing layers training only those adapter modules keeping everything else frozen model learns a new task using dramatically fewer trainable parameters](../images/adapters/1785945090807-577962633.png)

*This flow is exactly the practical process behind adapting a large model efficiently using adapters.*

### 4.3 Data flow

During the forward pass data flows through the frozen layers exactly as before with one extra small detour through each adapter. During the backward pass gradients still flow through the frozen layers to reach earlier adapters but the optimizer updates only adapter and head weights. This is why adapters save optimizer memory and storage but still need the activations of the full model in memory.

![Why use adapters instead of fully fine-tuning a large model including training dramatically fewer parameters saving memory and time letting one base model support several different swappable adapters and keeping the original pre-trained knowledge completely intact](../images/adapters/1785945093073-124381031.png)

*Recognizing these benefits together is exactly what a developer needs to see why adapters are a genuinely valuable efficient fine-tuning technique.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A team needing to adapt one large model to several different tasks trains a separate small adapter module for each specific task. The base model stays frozen and shared across every adapter letting different adapters swap in for different tasks without ever retraining the base.

![A team needing to adapt one large model to several different tasks a separate small adapter module trained for each specific task base model stays frozen and shared across every adapter different adapters swapped in for different tasks without retraining the base](../images/adapters/1785945095168-248659933.png)

*This end-to-end view is exactly how adapters fit into a real project needing to support several different tasks efficiently on one shared base model.*

### 5.2 Component interaction

- The earlier topics in this module covered PEFT and LoRA and QLoRA which share the same goal of training few parameters.
- The next topic in this module covers prompt tuning which learns soft prompt vectors instead of modules inside layers.
- The Deployment module later covers model serving where one base model with swappable adapters serves many tasks.

### 5.3 Scalability considerations

Each new task adds only an adapter of a few megabytes instead of a full model copy. One DistilBERT base of 268 MB with ten adapters of about 2 to 4 MB each is under 310 MB in total compared with 2.7 GB for ten full copies. The cost is that every adapter adds a little extra compute per layer at inference time.

### 5.4 Where it fits in production

Production teams use adapters when many tasks or many customers share one base model. Serving stacks such as vLLM and Text Generation Inference can keep many LoRA adapters loaded on one base model and pick one per request. Bottleneck adapters from the adapters library are more common in research and in multilingual setups.

---

## 6. Examples

### 6.1 Beginner example

Build a single bottleneck adapter in PyTorch and check its size and its identity behaviour at the start.

```python
import torch
from torch import nn

class BottleneckAdapter(nn.Module):
    def __init__(self, dim, bottleneck):
        super().__init__()
        self.down = nn.Linear(dim, bottleneck)
        self.act = nn.GELU()
        self.up = nn.Linear(bottleneck, dim)
        nn.init.zeros_(self.up.weight)
        nn.init.zeros_(self.up.bias)

    def forward(self, x):
        return x + self.up(self.act(self.down(x)))

adapter = BottleneckAdapter(dim=768, bottleneck=64)
x = torch.randn(2, 10, 768)
print("Adapter parameters:", sum(p.numel() for p in adapter.parameters()))
print("Output shape:", tuple(adapter(x).shape))
print("Starts as identity:", torch.equal(adapter(x), x))
```

Output:

```text
Adapter parameters: 99136
Output shape: (2, 10, 768)
Starts as identity: True
```

One adapter with hidden size 768 and bottleneck 64 has 768 x 64 + 64 + 64 x 768 + 768 = 99,136 parameters. Because the up projection starts at zero the output equals the input.

### 6.2 Intermediate example

In the Hugging Face PEFT library every trained set of task weights is called an adapter. Here two LoRA adapters are trained for two support tasks and then served from one base model by switching between them.

```python
import os
from peft import LoraConfig, PeftModel, TaskType, get_peft_model
from transformers import AutoModelForSequenceClassification

def load_base():
    return AutoModelForSequenceClassification.from_pretrained("distilbert-base-uncased", num_labels=2)

config = LoraConfig(task_type=TaskType.SEQ_CLS, r=8, lora_alpha=16, target_modules=["q_lin", "v_lin"])

for task in ["refunds", "delivery"]:
    model = get_peft_model(load_base(), config)
    if task == "refunds":
        model.print_trainable_parameters()
    model.save_pretrained(f"adapter-{task}")

print(sorted(os.listdir("adapter-refunds")))
print(f"Adapter file size: {os.path.getsize('adapter-refunds/adapter_model.safetensors') / 1e6:.1f} MB")

served = PeftModel.from_pretrained(load_base(), "adapter-refunds", adapter_name="refunds")
served.load_adapter("adapter-delivery", adapter_name="delivery")
print("Loaded adapters:", list(served.peft_config))
served.set_adapter("delivery")
print("Active adapter:", served.active_adapter)
```

Output (the Transformers loading warnings are omitted):

```text
trainable params: 739,586 || all params: 67,694,596 || trainable%: 1.0925
['README.md', 'adapter_config.json', 'adapter_model.safetensors']
Adapter file size: 3.0 MB
Loaded adapters: ['refunds', 'delivery']
Active adapter: delivery
```

DistilBERT names its attention projections q_lin and v_lin so target_modules must use those names. For sequence classification PEFT also trains and saves the classifier head which is why each adapter file is 3 MB. In a real project you would train each adapter with the Trainer before saving it.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Apple described this pattern publicly in 2024. Its Apple Intelligence foundation models use small task specific adapters for features such as summarisation and proofreading. The adapters are loaded and swapped on top of one shared on device base model so the phone never stores a full model per feature.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete implementation that inserts a bottleneck adapter after the feed forward sublayer of every DistilBERT layer and freezes everything else. It then checks three things. The model output does not change when the adapters are inserted. Only a small share of parameters is trainable. One training step changes the adapter but not the base.

```python
import torch
from torch import nn
from transformers import AutoModelForSequenceClassification, AutoTokenizer

class BottleneckAdapter(nn.Module):
    def __init__(self, dim, bottleneck):
        super().__init__()
        self.down = nn.Linear(dim, bottleneck)
        self.act = nn.GELU()
        self.up = nn.Linear(bottleneck, dim)
        nn.init.zeros_(self.up.weight)
        nn.init.zeros_(self.up.bias)

    def forward(self, x):
        return x + self.up(self.act(self.down(x)))

class FFNWithAdapter(nn.Module):
    def __init__(self, ffn, dim, bottleneck):
        super().__init__()
        self.ffn = ffn
        self.adapter = BottleneckAdapter(dim, bottleneck)

    def forward(self, x):
        return self.adapter(self.ffn(x))

def add_adapters(model, bottleneck=64):
    dim = model.config.dim
    for block in model.distilbert.transformer.layer:
        block.ffn = FFNWithAdapter(block.ffn, dim, bottleneck)
    for name, param in model.named_parameters():
        param.requires_grad = "adapter" in name or "classifier" in name
    return model

def count(model):
    total = sum(p.numel() for p in model.parameters())
    trainable = sum(p.numel() for p in model.parameters() if p.requires_grad)
    return trainable, total

if __name__ == "__main__":
    torch.manual_seed(0)
    tokenizer = AutoTokenizer.from_pretrained("distilbert-base-uncased")
    model = AutoModelForSequenceClassification.from_pretrained("distilbert-base-uncased", num_labels=2)
    model.eval()

    batch = tokenizer(["Refund not received yet", "Thanks the issue is fixed"], return_tensors="pt", padding=True)
    with torch.no_grad():
        before = model(**batch).logits

    model = add_adapters(model)
    with torch.no_grad():
        after = model(**batch).logits
    print("Same output right after inserting adapters:", torch.allclose(before, after))

    trainable, total = count(model)
    print(f"Trainable: {trainable:,} of {total:,} ({100 * trainable / total:.2f}%)")

    base_before = model.distilbert.transformer.layer[0].attention.q_lin.weight.clone()
    adapter_before = model.distilbert.transformer.layer[0].ffn.adapter.up.weight.clone()

    model.train()
    optimizer = torch.optim.AdamW([p for p in model.parameters() if p.requires_grad], lr=1e-3)
    loss = model(**batch, labels=torch.tensor([0, 1])).loss
    loss.backward()
    optimizer.step()

    print("Base weights changed:", not torch.equal(base_before, model.distilbert.transformer.layer[0].attention.q_lin.weight))
    print("Adapter weights changed:", not torch.equal(adapter_before, model.distilbert.transformer.layer[0].ffn.adapter.up.weight))
```

Output (the Transformers loading warnings are omitted):

```text
Same output right after inserting adapters: True
Trainable: 1,186,946 of 67,549,826 (1.76%)
Base weights changed: False
Adapter weights changed: True
```

### 7.2 Code explanation

- BottleneckAdapter is the down projection GELU up projection and residual from the Houlsby design.
- FFNWithAdapter wraps each layer's feed forward block so its output passes through the adapter before the residual and layer norm of the transformer block.
- add_adapters freezes every weight except the adapters and the classification head. The pattern classifier also matches pre_classifier which is why the head adds 592,130 trainable parameters.
- The six adapters add 594,816 parameters which is under 1 percent of the base model.
- The final check proves the optimizer touched only adapter weights while the base weights stayed frozen.

### 7.3 Best coding practices

- Initialise the up projection to zero so training starts from the original model behaviour.
- Check trainable parameter counts before training to confirm the base is frozen.
- Save each task's adapter separately with a clear name and record the base model it was trained on.
- Use the library implementations from adapters or PEFT in real projects instead of hand written modules.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- adapters from AdapterHub which replaced the older adapter-transformers package and supports bottleneck adapters AdapterFusion and many other methods.
- Hugging Face PEFT which provides LoRA prompt tuning IA3 and more and saves each as an adapter folder.
- Transformers which can load PEFT adapters directly with model.load_adapter.

### 8.2 Frameworks

vLLM and Text Generation Inference can serve many LoRA adapters on one base model at the same time. LoRAX from Predibase was built specifically for serving thousands of fine-tuned adapters on one GPU.

### 8.3 Tools

The Hugging Face Hub stores adapters as small repositories that point to their base model in adapter_config.json. AdapterHub hosts a collection of pre-trained bottleneck adapters for many tasks and languages.

### 8.4 When to use each

Use bottleneck adapters when you want stable modular task modules or want to combine them with AdapterFusion. Use LoRA when inference latency matters because it can be merged. Use full fine-tuning only when one task needs the highest possible accuracy and you can afford a full copy of the model.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Adapters train about 1 to 4 percent of the parameters which saves optimizer memory and training time.
- Each task is a small file so one base model can serve many tasks.
- The base model is never changed so there is no catastrophic forgetting of pre-trained knowledge.

### 9.2 Drawbacks

- Bottleneck adapters add extra layers in series which adds a little inference latency and cannot be merged away.
- Activation memory during training is still close to full fine-tuning because the whole model runs forward and backward.
- On some hard tasks adapters can trail full fine-tuning by a small margin.

### 9.3 Trade-offs

A larger bottleneck size gives the adapter more capacity and usually better accuracy but more parameters and more latency. Most teams start with a bottleneck of 16 to 64 for a base sized model and increase it only if validation accuracy is clearly lower than full fine-tuning.

### 9.4 Common mistakes

- Forgetting to freeze the base model so all weights train and the savings disappear.
- Initialising the up projection randomly so the model output is damaged before training starts.
- Using module names from another architecture in target_modules such as query for DistilBERT which uses q_lin.
- Loading an adapter on a different base model than the one it was trained on.

---

## 10. Best Practices

### 10.1 Industry standards

Standard practice is to keep the base strictly frozen and store each adapter with the exact base model name and revision it was trained on.

### 10.2 Optimization techniques

Tune the bottleneck size and the learning rate first. Adapters usually need a higher learning rate than full fine-tuning such as 1e-4 to 1e-3.

### 10.3 Performance recommendations

Compare the adapter against a full fine-tuning baseline or a LoRA baseline on the same validation set. If latency matters measure it with the adapter active because bottleneck adapters add work to every layer.

---

## 11. Real Company Usage

### 11.1 Google Research

The 2019 Houlsby paper from Google introduced bottleneck adapters and showed near full fine-tuning accuracy on GLUE with about 3.6 percent extra parameters per task.

Netflix uses adapter-style fine-tuning to support several text understanding tasks efficiently.

### 11.2 Apple

Apple's 2024 report on its Apple Intelligence foundation models describes task specific adapters that are swapped on one shared base model on device.

Uber uses adapter-style fine-tuning to support several support and text tasks efficiently.

### 11.3 AdapterHub

AdapterHub is an open framework from academic researchers that hosts shared bottleneck adapters and the adapters library used in many multilingual research projects.

Airbnb uses adapter-style fine-tuning to support several review and listing tasks efficiently.

### 11.4 Predibase LoRAX

Predibase open sourced LoRAX to serve many fine-tuned LoRA adapters on one base model and one GPU by loading adapters on demand.

Spotify uses adapter-style fine-tuning to support several content understanding tasks efficiently.

Stripe uses adapter-style fine-tuning to support several support and text tasks efficiently.

Amazon uses adapter-style fine-tuning to support several language and vision tasks efficiently.

### 11.5 Production architecture

A typical production architecture loads one frozen base model on the GPU and keeps a registry of adapters by task or customer. A router reads each request picks the right adapter and the server applies it for that request only.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Add bottleneck adapters to DistilBERT and train them on a small sentiment dataset then compare accuracy and file size with full fine-tuning.

### 12.2 Step-by-step implementation

1. Load distilbert-base-uncased and insert adapters with the code from section 7.
2. Confirm that the output is unchanged and that under 2 percent of parameters are trainable.
3. Train for one epoch on a small sentiment dataset and record validation accuracy.
4. Save only the trainable weights and compare their size with the full model.
5. Train a second adapter on another task and switch between the two on the same base.

### 12.3 Production-ready approach

A production-ready approach uses a maintained library such as adapters or PEFT stores each adapter with its base model name and evaluation score and serves many adapters from one base with per request routing.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is leaving the base model trainable so memory use and checkpoint size are the same as full fine-tuning. Another is a module name error from get_peft_model when target_modules does not match the architecture.

### 13.2 Debugging techniques

Print the trainable parameter count and list the names of trainable parameters. If anything outside the adapters and the head appears the freezing step is wrong. Print model.named_modules to find the correct layer names for target_modules.

### 13.3 Monitoring

Monitor which adapter is currently active in a multi-task serving system ensuring the correct one is used for each incoming request.

### 13.4 Logging

Log which adapter and base model combination was used for a given prediction supporting debugging in a multi-adapter system.

### 13.5 Security

Ensure adapters trained on sensitive data are stored and swapped with the same access controls as the base model.

### 13.6 Cost optimization

Adapters dramatically reduce storage cost compared to maintaining many separate fully fine-tuned model copies for different tasks.

---

## 14. Summary

### 14.1 Key takeaways

- An adapter is a down projection then a nonlinearity then an up projection with a residual connection inside each layer.
- Only adapters and the task head train while the base model stays frozen.
- Bottleneck adapters cannot be merged and add a little latency while LoRA can be merged.
- In PEFT every saved set of task weights is called an adapter and can be swapped with set_adapter.

### 14.2 Important points to remember

- Keep the base model frozen and check the trainable parameter count.
- Start the up projection at zero so training starts from the original model.
- Store adapters with the base model they belong to.
- The next topic covers prompt tuning which learns soft prompt vectors instead.

### 14.3 Quick revision

Adapters insert small bottleneck modules into a frozen pre-trained model so it can learn a new task with about 1 to 4 percent of the parameters while keeping its original knowledge intact. Many adapters can share one base model and be swapped per task. The next topic covers prompt tuning which learns soft prompt vectors instead.

