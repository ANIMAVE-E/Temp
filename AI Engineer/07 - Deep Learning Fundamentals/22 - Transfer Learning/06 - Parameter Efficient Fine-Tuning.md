# Parameter Efficient Fine-Tuning

*AI Engineer › Deep Learning Fundamentals › Transfer Learning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/parameter-efficient-fine-tuning

The previous lesson covered domain adaptation that adjusts a model to a shifted data distribution. This lesson covers parameter efficient fine-tuning that trains only a small number of extra parameters instead of the whole model.

![Most of a model frozen with only a small number of new parameters actually trained much cheaper than full fine-tuning](../images/parameter-efficient-fine-tuning/1785843953065-273883964.png)

*This is exactly what parameter efficient fine-tuning does: it adapts a model by training only a small number of new parameters.*

---

## 1. Introduction

### 1.1 What is it?

Parameter efficient fine-tuning adapts a pretrained model to a new task by training only a small number of extra parameters while keeping most of the original model frozen.

### 1.2 Why does it exist?

Parameter efficient fine-tuning exists because full fine-tuning of very large models is expensive both in compute and storage especially when many different tasks each need their own adapted model.

### 1.3 Why should you learn it?

Parameter efficient fine-tuning has become one of the most practical ways to adapt today's very large language models making it an essential technique for working with modern AI systems.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Adding a small accessory to an existing outfit changes its look without needing to buy an entirely new wardrobe. Parameter efficient fine-tuning works the same way adding a small trainable piece to a model instead of rebuilding the whole thing.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team needs to adapt a huge pretrained model to many different customers but storing a full copy of the model for each customer is far too expensive. Parameter efficient fine-tuning lets them store just a small set of extra parameters per customer instead.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without parameter efficient fine-tuning adapting very large models to many tasks would require enormous compute and storage making full fine-tuning impractical at scale.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Parameter efficient fine-tuning (PEFT) | Adapting a model by training only a small number of parameters while the pretrained weights stay frozen |
| Adapter module | A small bottleneck network inserted inside each transformer layer and trained while the rest stays frozen |
| LoRA | Low Rank Adaptation. It adds a trainable low rank update B times A next to a frozen weight matrix. It is covered in depth in the Fine-Tuning LLMs module of this course |
| Rank r | The inner size of the LoRA matrices. Small values like 4 8 or 16 are common |
| Prompt tuning and prefix tuning | Methods that learn a few virtual token vectors added to the input or to each layer's attention while the model stays frozen |
| BitFit | A method that trains only the bias terms of the model |

### 3.2 Fundamental principles

Full fine-tuning updates all model weights. PEFT freezes all of them and trains a tiny set of new or selected weights instead. It works because the change a task needs is usually simple. The LoRA paper showed that the weight update needed for a new task has a low intrinsic rank. So a d by d update can be written as B times A where B is d by r and A is r by d with r much smaller than d. For BERT's 768 by 768 attention matrices with r equal to 8 that is 12,288 trainable numbers instead of 589,824.

![Full fine-tuning updating all model weights parameter efficient fine-tuning updating a tiny fraction of weights and these being two approaches to adaptation](../images/parameter-efficient-fine-tuning/1785773864229-134379511.png)

*This comparison highlights exactly why parameter efficient fine-tuning has become so popular for very large models.*

### 3.3 Important components

- A frozen pretrained model providing the bulk of the model's knowledge.
- Small trainable modules placed inside the model. Adapters go between sublayers. LoRA sits beside the attention or MLP weight matrices. Prompt tuning adds vectors at the input.
- A trainable task head when the task needs new outputs such as class labels.
- A combined forward pass where the frozen and trainable parts are used together.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Load a pretrained model and freeze all of its original weights.
> - Add a small trainable adapter module at one or more points in the model.
> - Train only the adapter module's parameters on the task-specific data.
> - Combine the frozen model and trained adapter for inference on the new task.

### 4.2 Internal processing

For LoRA the frozen weight W stays exactly as it was. The layer output becomes W x plus a scaled B A x. B starts at zero so on the first step the model behaves exactly like the pretrained one. Only A and B receive gradients. Optimiser state is needed only for them which is the main memory saving. After training B A can be added into W once. The merged model then runs at the same speed as the original with no extra inference cost.

![A frozen pretrained model with a small trainable adapter module added and the combined output using both parts](../images/parameter-efficient-fine-tuning/1785773865568-756953239.png)

*This small addition is enough to adapt a huge frozen model to a new task without touching its original weights.*

### 4.3 Data flow

Task data flows through the frozen model as usual. At every place where a LoRA module or adapter is attached its small output is added to the frozen layer's output. Gradients flow back through the frozen layers to reach those modules but only the small modules and the task head are updated.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This module covered adapting a pretrained model to new tasks from pretraining through parameter efficient fine-tuning. The next module covers embeddings representing words and sentences as vectors.

![This module covering adapting a pretrained model to new tasks and the next module covering representing words and sentences as vectors](../images/parameter-efficient-fine-tuning/1785773866888-214194993.png)

*Embeddings covered in the next module are actually a concept this entire module quietly depended on since every adapted model represents its input as vectors internally.*

### 5.2 Component interaction

- PEFT builds on the frozen layer idea from earlier in this module but freezes everything and adds new small modules.
- It offers a lightweight alternative to the full fine-tuning covered earlier in this module.
- Domain adaptation from the previous lesson often uses one PEFT adapter per domain.
- LoRA QLoRA and prompt tuning are covered in depth in the Fine-Tuning LLMs module later in this course.

### 5.3 Scalability considerations

Parameter efficient fine-tuning scales well across many tasks since each task only needs a small adapter stored separately while the large frozen model is shared across all of them.

### 5.4 Where it fits in production

Production systems serving many customers or tasks often use parameter efficient fine-tuning to avoid storing a full separate model copy for each one.

---

## 6. Examples

### 6.1 Beginner example

Building a LoRA layer by hand. This PyTorch code wraps one frozen 768 by 768 linear layer with a rank 8 LoRA update. It checks three facts. The output matches the base layer at the start. Only about 2 percent of the weights are trainable. And the update can be merged back into a single plain layer.

```python
import torch
import torch.nn as nn

class LoRALinear(nn.Module):
    def __init__(self, base: nn.Linear, r=8, alpha=16):
        super().__init__()
        self.base = base
        for p in self.base.parameters():
            p.requires_grad = False
        self.A = nn.Parameter(torch.randn(r, base.in_features) * 0.01)
        self.B = nn.Parameter(torch.zeros(base.out_features, r))
        self.scale = alpha / r

    def forward(self, x):
        return self.base(x) + (x @ self.A.T @ self.B.T) * self.scale

torch.manual_seed(0)
base = nn.Linear(768, 768)
layer = LoRALinear(base, r=8, alpha=16)

x = torch.randn(4, 768)
print("same output as base at start:", torch.allclose(layer(x), base(x)))

frozen = sum(p.numel() for p in layer.base.parameters())
trainable = sum(p.numel() for p in layer.parameters() if p.requires_grad)
print(f"frozen weights: {frozen:,}")
print(f"trainable LoRA weights: {trainable:,} ({100 * trainable / frozen:.2f}% of the layer)")

with torch.no_grad():
    layer.B.normal_(0, 0.01)
    merged = nn.Linear(768, 768)
    merged.weight.copy_(base.weight + layer.scale * layer.B @ layer.A)
    merged.bias.copy_(base.bias)
print("merged layer matches LoRA layer:", torch.allclose(merged(x), layer(x), atol=1e-5))
```

Output:

```text
same output as base at start: True
frozen weights: 590,592
trainable LoRA weights: 12,288 (2.08% of the layer)
merged layer matches LoRA layer: True
```

### 6.2 Intermediate example

Separate small adapters for multiple customers on top of one shared frozen model. Here two banks each get their own LoRA adapter. Each one is saved on its own and is tiny compared to the 440 MB BERT base model in 32 bit floats.

```python
import os
from transformers import AutoModelForSequenceClassification
from peft import LoraConfig, TaskType, get_peft_model

base_model = AutoModelForSequenceClassification.from_pretrained("google-bert/bert-base-uncased", num_labels=2)
config = LoraConfig(task_type=TaskType.SEQ_CLS, r=8, lora_alpha=16, target_modules=["query", "value"])

model = get_peft_model(base_model, config, adapter_name="bank_a")
model.add_adapter("bank_b", config)

for name in ["bank_a", "bank_b"]:
    model.set_adapter(name)
    model.save_pretrained("./adapters", selected_adapters=[name])

sizes = []
for root, _, files in os.walk("./adapters"):
    for f in files:
        if f.endswith(".safetensors"):
            path = os.path.join(root, f)
            sizes.append((path, os.path.getsize(path) / 1e6))
for path, mb in sorted(sizes):
    print(path, f"{mb:.2f} MB")
```

Output:

```text
./adapters/bank_a/adapter_model.safetensors 1.19 MB
./adapters/bank_b/adapter_model.safetensors 1.19 MB
```

At serving time you load the base model once. Then PeftModel.from_pretrained or load_adapter attaches each saved adapter and set_adapter switches between them per request. Each file holds the LoRA weights plus that customer's trained classifier head.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Serving systems such as vLLM and LoRAX can keep one base language model in GPU memory and apply a different LoRA adapter to each request. One GPU can then serve many fine-tuned variants. Without this each customer would need a full model copy.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example using the peft library to add LoRA to a frozen BERT classifier. Note the task_type argument.

```python
from transformers import AutoModelForSequenceClassification
from peft import LoraConfig, TaskType, get_peft_model

base_model = AutoModelForSequenceClassification.from_pretrained("google-bert/bert-base-uncased", num_labels=2)

config = LoraConfig(
    task_type=TaskType.SEQ_CLS,
    r=8,
    lora_alpha=16,
    lora_dropout=0.1,
    target_modules=["query", "value"],
)
model = get_peft_model(base_model, config)
model.print_trainable_parameters()

extra = [name for name, p in model.named_parameters() if p.requires_grad and "lora_" not in name]
print("trainable non-LoRA weights:", extra)
```

Output:

```text
trainable params: 296,450 || all params: 109,780,228 || trainable%: 0.2700
trainable non-LoRA weights: ['base_model.model.classifier.modules_to_save.default.weight', 'base_model.model.classifier.modules_to_save.default.bias']
```

### 7.2 Code explanation

- LoraConfig sets the rank r the scaling lora_alpha and which modules get LoRA. In BERT the attention projections are named query key and value.
- task_type=TaskType.SEQ_CLS tells peft that the new classifier head must stay trainable and be saved with the adapter. Leaving it out is a silent bug because the head stays frozen at random values.
- get_peft_model freezes every original weight and inserts the LoRA matrices.
- The 296,450 trainable weights are 294,912 LoRA weights plus 1,538 head weights. That is 2 matrices times 12 layers times 12,288 plus 768 times 2 plus 2.

### 7.3 Best coding practices

- Verify the trainable parameter count is small before starting training confirming the adapter setup worked correctly.
- Store each task's trained adapter separately keeping the shared frozen base model reusable across tasks.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face PEFT providing LoRA adapters prefix tuning prompt tuning IA3 and more behind one API.
- Hugging Face Transformers providing the pretrained models that PEFT adapts.
- bitsandbytes for loading a base model in 4 bit so LoRA can be trained on top which is the QLoRA method covered later in the course.

### 8.2 Frameworks

Most modern large language model frameworks now include built-in support for parameter efficient fine-tuning techniques.

### 8.3 Tools

Serving engines such as vLLM and LoRAX load many LoRA adapters on top of one base model and pick the right adapter per request.

### 8.4 When to use each

Use parameter efficient fine-tuning when adapting very large models or serving many different tasks. Use full fine-tuning when maximum task performance matters more than efficiency.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Requires far less compute and storage than full fine-tuning especially for very large models.
- Allows many task-specific adapters to share one common frozen base model.

### 9.2 Drawbacks

- May not reach quite the same peak performance as full fine-tuning on some tasks especially when the target domain is very different from pretraining.
- Choosing the rank target modules and learning rate requires some experimentation. LoRA usually needs a higher learning rate than full fine-tuning such as 1e-4 to 3e-4.

### 9.3 Trade-offs

Parameter efficient fine-tuning trades a small amount of potential task performance for major savings in compute and storage compared to full fine-tuning.

### 9.4 Common mistakes

- Using an adapter that is too small for a task that truly needs more capacity to adapt well.
- Forgetting to freeze the base model accidentally training the full model instead of just the adapter.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice increasingly favors parameter efficient fine-tuning for adapting very large pretrained models reserving full fine-tuning for cases with ample compute and a strong need for peak performance.

### 10.2 Optimization techniques

Experiment with adapter size and which parts of the model it targets to find the best balance of efficiency and task performance.

### 10.3 Performance recommendations

Compare parameter efficient fine-tuning against full fine-tuning on a representative task before committing to one approach for production use.

---

## 11. Real Company Usage

### 11.1 Microsoft

LoRA was introduced by Hu and others at Microsoft in 2021. The paper fine-tuned GPT-3 175B with about 10,000 times fewer trainable parameters than full fine-tuning and matched its quality.

### 11.2 Google

Houlsby and others at Google introduced adapter modules for NLP in 2019. Lester and others at Google introduced prompt tuning in 2021 and showed it closes the gap with full fine-tuning as models grow.

### 11.3 Apple

Apple described in 2024 that its on device foundation model uses small LoRA adapters that are swapped in for different features on top of one shared base model.

### 11.4 University of Washington

Dettmers and others introduced QLoRA in 2023. It trains LoRA adapters on a 4 bit quantised base model so a 65B model could be fine-tuned on a single 48 GB GPU.

### 11.5 Hugging Face

Hugging Face maintains the open source PEFT library used by most open model fine-tuning scripts.

### 11.6 Cloud platforms

Managed services such as Amazon Bedrock and Google Vertex AI offer parameter efficient tuning for supported models so customers do not need to manage full model copies.

### 11.7 Production architecture

A typical production system serves one large shared frozen model alongside many small task-specific adapters keeping storage and compute costs manageable.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Use parameter efficient fine-tuning to adapt a pretrained text classifier to a new task comparing it against full fine-tuning.

### 12.2 Step-by-step implementation

1. Load a pretrained model and freeze its original weights.
2. Add a small trainable adapter using a library like PEFT.
3. Train only the adapter on a task-specific dataset.
4. Compare its performance training time and storage cost against a fully fine-tuned model.

### 12.3 Production-ready approach

A production-ready approach stores each task's adapter separately and loads the appropriate one alongside the shared frozen base model at serving time.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common bug is forgetting task_type or modules_to_save so the new task head stays frozen at its random start. Accuracy then stays near chance even though loss moves a little. Another is wrong target_modules names. Different models name their layers differently such as query and value in BERT and q_proj and v_proj in Llama. A third is loading an adapter onto a different base model version than the one it was trained on.

### 13.2 Debugging techniques

Print the trainable parameter count to confirm only the adapter not the full base model is being trained.

### 13.3 Monitoring

Monitor training speed and memory usage that should be noticeably lower than full fine-tuning when the setup is correct.

### 13.4 Logging

Log which adapter configuration and base model version were used for each trained adapter for reproducibility.

### 13.5 Security

Store and manage adapters carefully since a mismatched adapter and base model pairing can produce unpredictable outputs.

### 13.6 Cost optimization

Sharing one frozen base model across many small adapters dramatically reduces both training and storage costs compared to maintaining separate full models.

---

## 14. Summary

### 14.1 Key takeaways

- Parameter efficient fine-tuning trains only a small number of extra parameters keeping the base model frozen.
- It dramatically reduces compute and storage costs compared to full fine-tuning.
- It allows one shared frozen model to serve many different tasks through separate small adapters.

### 14.2 Important points to remember

- This closes out the transfer learning module covering pretraining fine-tuning frozen layers domain adaptation and PEFT.
- LoRA learns a low rank update B A beside each frozen weight and can be merged back after training.
- LoRA QLoRA and prompt tuning are covered in depth in the Fine-Tuning LLMs module later in this course.
- The next module covers embeddings representing words and sentences as vectors.

### 14.3 Quick revision

Parameter efficient fine-tuning adapts a large pretrained model by training only a small number of extra parameters keeping the rest of the model frozen. This wraps up transfer learning. The next module covers embeddings exploring how words and sentences get represented as vectors.

