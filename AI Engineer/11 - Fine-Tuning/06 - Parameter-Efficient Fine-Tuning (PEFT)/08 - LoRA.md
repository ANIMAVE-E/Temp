# LoRA

*AI Engineer › Fine-Tuning › Parameter-Efficient Fine-Tuning (PEFT)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/lora

The previous lesson covered full fine-tuning updating every weight in the model. This lesson covers LoRA that updates only a small added set of weights instead dramatically reducing cost.

![Original weights frozen while small low rank matrices are added and trained requiring much fewer trainable parameters](../images/lora/1785844181595-394025302.png)

*This is exactly what LoRA does: it trains small added matrices instead of the full model dramatically cutting the trainable parameter count.*

---

## 1. Introduction

### 1.1 What is it?

LoRA short for Low-Rank Adaptation freezes every pretrained weight and learns the change to a weight matrix as the product of two thin matrices. For a frozen weight W of shape d by k LoRA trains B of shape d by r and A of shape r by k where the rank r is small such as 8 or 16. The layer then computes W x plus (alpha / r) times B A x. It was introduced by Hu and colleagues at Microsoft in 2021.

### 1.2 Why does it exist?

The previous lesson showed that full fine-tuning needs about 16 bytes per parameter mostly for gradients and optimizer states. Frozen weights need neither. The LoRA paper also observed that the weight change needed to adapt a pretrained model has low intrinsic rank so two thin matrices can capture most of it. On GPT-3 175B the authors reported about 10000 times fewer trainable parameters and about 3 times less GPU memory than full fine-tuning with comparable quality.

### 1.3 Why should you learn it?

LoRA is the default way most teams fine-tune open LLMs today. QLoRA in the next lesson builds directly on it and serving engines such as vLLM can host many LoRA adapters on one base model so understanding r alpha and target modules is everyday practical knowledge.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Adding a small adjustable insert to an existing pair of glasses lets someone fine-tune their vision correction without needing an entirely new pair of glasses. LoRA works the same way adding a small trainable piece to a model instead of rebuilding it entirely.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants to adapt a huge language model to their specific task but cannot afford the compute cost of full fine-tuning. LoRA solves this directly training only a small set of added weights while keeping the rest of the model frozen.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a technique like LoRA adapting today's largest language models would remain out of reach for teams without massive compute budgets.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| LoRA | Low-Rank Adaptation which learns a weight change as B times A while W stays frozen |
| Rank (r) | The inner size of A and B. It sets how many numbers LoRA trains and how expressive the update is |
| Alpha | A scaling constant. The update is multiplied by alpha / r |
| Target modules | The layers that receive LoRA matrices such as the attention projections q_proj and v_proj |
| Adapter | The saved A and B matrices for one task which are tiny compared with the base model |
| Merging | Adding (alpha / r) B A into W after training so inference needs no extra computation |

### 3.2 Fundamental principles

A full update to a 4096 by 4096 matrix has about 16.8 million numbers. LoRA with r = 8 trains A with 8 times 4096 numbers and B with 4096 times 8 numbers which is 65536 in total or 0.39 percent. B starts at zero so B A is zero and the model behaves exactly like the base model at the first step. Training then moves A and B to whatever low rank change best reduces the loss.

![Frozen original weights and small trainable LoRA matrices being added together to produce combined output used for the task](../images/lora/1785775961763-682001289.png)

*This addition of small trainable matrices on top of frozen weights is exactly what makes LoRA so much cheaper than full fine-tuning.*

### 3.3 Important components

- The frozen pretrained model providing the bulk of the model's knowledge.
- Small trainable low-rank matrices added at specific points in the model.
- A rank setting controlling exactly how large these added matrices are.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Load a pretrained model and freeze all of its original weights.
> - Add small low-rank trainable matrices at specific layers often the attention layers covered in an earlier module.
> - Train only these small added matrices on the task-specific data.
> - Combine the frozen model and trained LoRA matrices for inference on the new task.

### 4.2 Internal processing

During the forward pass the input goes through the frozen W and through the small path A then B in parallel and the two results are added. During the backward pass gradients are still computed through the frozen layers so activations remain in memory but only A and B get gradients and optimizer states. After training you can keep the adapter separate or merge it into W so inference has no extra latency.

### 4.3 Data flow

Input x flows into the frozen weight W and into the LoRA branch at the same time. The branch first squeezes x down to r numbers with A then expands back with B and scales by alpha / r. The two outputs are summed and passed on to the next part of the transformer block.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Full fine-tuning trains millions or billions of trainable weights. LoRA trains only a tiny fraction of that. This leads to much faster cheaper training.

![Full fine-tuning having millions or billions of trainable weights LoRA having only a tiny fraction trainable and this leading to much faster cheaper training](../images/lora/1785775963113-375096020.png)

*This dramatic reduction in trainable weights is exactly why LoRA has become such a popular alternative to full fine-tuning covered in the previous lesson.*

### 5.2 Component interaction

- LoRA is one form of the parameter efficient fine-tuning idea from the earlier Transfer Learning module.
- It removes most of the gradient and optimizer memory that made full fine-tuning in the previous lesson expensive.
- QLoRA in the next lesson keeps the same adapters but stores the frozen base model in 4 bit to cut its memory too.

### 5.3 Scalability considerations

Adapters are small so one base model can be shared by many tasks or customers. Serving engines such as vLLM and LoRAX can load many adapters at once and apply a different adapter to each request in the same batch.

### 5.4 Where it fits in production

Production systems that serve many customers or tasks train one adapter per use case and keep a single copy of the base model on the GPUs. When only one adapter is needed it is usually merged into the base weights before deployment.

---

## 6. Examples

### 6.1 Beginner example

This example builds a LoRA layer by hand in PyTorch around a 4096 by 4096 linear layer. It checks that the layer starts out identical to the base layer and counts the trainable numbers.

```python
import torch
import torch.nn as nn

class LoRALinear(nn.Module):
    def __init__(self, base: nn.Linear, r=8, alpha=16):
        super().__init__()
        self.base = base
        self.base.weight.requires_grad_(False)
        self.base.bias.requires_grad_(False)
        self.A = nn.Parameter(torch.randn(r, base.in_features) * 0.01)
        self.B = nn.Parameter(torch.zeros(base.out_features, r))
        self.scale = alpha / r

    def forward(self, x):
        return self.base(x) + (x @ self.A.T @ self.B.T) * self.scale

torch.manual_seed(0)
base = nn.Linear(4096, 4096)
layer = LoRALinear(base, r=8, alpha=16)

x = torch.randn(2, 4096)
print("same output as base at start:", torch.allclose(layer(x), base(x)))

full = base.weight.numel()
lora = layer.A.numel() + layer.B.numel()
print(f"full update: {full:,} weights, LoRA r=8: {lora:,} weights ({100 * lora / full:.2f}%)")
```

```text
same output as base at start: True
full update: 16,777,216 weights, LoRA r=8: 65,536 weights (0.39%)
```

Because B is initialised to zero the LoRA branch adds nothing at the start. That is important because training begins from exactly the pretrained behaviour. Only A and B have requires_grad set so the optimizer never touches the 16.8 million base weights.

### 6.2 Intermediate example

Choosing r and target modules is the main decision. This table shows how the trainable count changes for GPT-2 small when you change them. The counts come from wrapping GPT-2 with PEFT for each setting and the first row matches the output of the code in section 7.1.

| Target modules | Rank r | Trainable parameters | Share of all parameters |
|---|---|---|---|
| c_attn (query key value) | 8 | 294,912 | 0.24% |
| c_attn | 16 | 589,824 | 0.47% |
| c_attn and c_proj (GPT-2 uses this name for both the attention and MLP output layers) | 8 | 811,008 | 0.65% |
| All linear layers c_attn c_proj and c_fc | 8 | 1,179,648 | 0.94% |
| Full fine-tuning | none | 124,439,808 | 100% |

Doubling r doubles the trainable count. Adding more target modules such as the MLP layers usually helps on harder tasks. A common starting point for 7B models is r between 8 and 16 with alpha set to twice r on all attention and MLP projection layers.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Apple's 2024 report on its on device foundation model describes small LoRA style adapters fine-tuned for individual features such as summarisation and proofreading. The adapters are loaded on top of one shared base model so each feature does not need its own full model on the phone.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example that adds LoRA to GPT-2 with the PEFT library trains it for a few steps saves the adapter and merges it into the base model.

```python
import os

import torch
from datasets import Dataset
from peft import LoraConfig, get_peft_model
from transformers import (
    AutoModelForCausalLM,
    AutoTokenizer,
    DataCollatorForLanguageModeling,
    Trainer,
    TrainingArguments,
)

torch.manual_seed(0)
tokenizer = AutoTokenizer.from_pretrained("gpt2")
tokenizer.pad_token = tokenizer.eos_token
base_model = AutoModelForCausalLM.from_pretrained("gpt2")

config = LoraConfig(
    r=8,
    lora_alpha=16,
    lora_dropout=0.05,
    target_modules=["c_attn"],
    fan_in_fan_out=True,
    task_type="CAUSAL_LM",
)
model = get_peft_model(base_model, config)
model.print_trainable_parameters()

texts = [
    "Customer: Where is my order? Agent: Please share your order ID and I will check the status for you.",
    "Customer: I want to return a product. Agent: You can start a return from My Orders within 7 days of delivery.",
] * 16
dataset = Dataset.from_dict({"text": texts}).map(
    lambda batch: tokenizer(batch["text"], truncation=True, max_length=48),
    batched=True,
    remove_columns=["text"],
)

trainer = Trainer(
    model=model,
    args=TrainingArguments(
        output_dir="./gpt2-lora",
        learning_rate=2e-4,
        num_train_epochs=2,
        per_device_train_batch_size=8,
        save_strategy="no",
        report_to="none",
    ),
    train_dataset=dataset,
    data_collator=DataCollatorForLanguageModeling(tokenizer=tokenizer, mlm=False),
)
print(f"final training loss: {trainer.train().training_loss:.3f}")

model.save_pretrained("./support-adapter")
size_mb = os.path.getsize("./support-adapter/adapter_model.safetensors") / 1e6
print(f"adapter file: {size_mb:.1f} MB")

merged = model.merge_and_unload()
print(type(merged).__name__)
```

One run printed the following. The loss changes slightly across hardware.

```text
trainable params: 294,912 || all params: 124,734,720 || trainable%: 0.2364
final training loss: 3.782
adapter file: 1.2 MB
GPT2LMHeadModel
```

### 7.2 Code explanation

- LoraConfig sets r=8 and lora_alpha=16 so the update is scaled by 2 and lora_dropout adds a little regularisation.
- GPT-2 stores attention weights in a Conv1D layer with the matrix transposed so fan_in_fan_out=True is needed. Llama style models use nn.Linear and leave it False.
- task_type="CAUSAL_LM" tells PEFT which model wrapper to build.
- get_peft_model freezes all base weights and inserts A and B into every c_attn layer which gives 294912 trainable numbers.
- save_pretrained writes only the adapter which is about 1.2 MB compared with about 500 MB for GPT-2 itself.
- merge_and_unload folds B A into the base weights and returns a plain GPT2LMHeadModel with no LoRA layers left.

### 7.3 Best coding practices

- Start with r = 8 or 16 and lora_alpha = 2 x r and only raise r if evaluation shows underfitting.
- Target all attention and MLP projections for harder tasks and only attention for light style changes.
- Use a higher learning rate than full fine-tuning such as 1e-4 to 2e-4 because far fewer weights are trained.
- Always call print_trainable_parameters to confirm the base model is frozen.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face PEFT which provides LoraConfig get_peft_model and merging.
- Hugging Face TRL whose SFTTrainer accepts a peft_config directly.
- Unsloth Axolotl and LLaMA-Factory which wrap LoRA training with ready made recipes.
- vLLM and LoRAX for serving many adapters on one base model.

### 8.2 Frameworks

Fine-tuning frameworks such as torchtune Axolotl and LLaMA-Factory include LoRA recipes for popular open models. Many also support variants such as DoRA and rsLoRA which change how the update is scaled or split.

### 8.3 Tools

The Hugging Face Hub stores adapters as small repositories that point to their base model. PEFT can load several adapters onto one model and switch between them with set_adapter.

### 8.4 When to use each

Use LoRA when adapting very large models efficiently matters most. Use full fine-tuning covered in the previous lesson when maximum performance justifies the extra cost.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Dramatically reduces trainable parameters compared to full fine-tuning.
- Allows many task-specific LoRA adapters to share one common frozen base model.

### 9.2 Drawbacks

- Can trail full fine-tuning on tasks that need large changes such as learning a new language or a lot of new knowledge.
- Rank alpha target modules and learning rate all need tuning.
- Activations of the frozen model still need memory so very long sequences can still run out of GPU memory.
- An adapter only works with the exact base model it was trained on.

### 9.3 Trade-offs

LoRA trades a small amount of potential performance for major savings in compute and storage compared to full fine-tuning.

### 9.4 Common mistakes

- Choosing a rank too low for a task that needs more capacity.
- Using the small learning rate of full fine-tuning so the adapter barely learns.
- Loading an adapter on a different base model version than the one it was trained on.
- Forgetting fan_in_fan_out for GPT-2 style Conv1D layers.

---

## 10. Best Practices

### 10.1 Industry standards

LoRA or QLoRA is now the usual first choice for adapting open LLMs with full fine-tuning reserved for large datasets and labs training base and chat models.

### 10.2 Optimization techniques

Run a small sweep over r of 8 16 and 32 and over target modules of attention only versus all linear layers. Keep the setting that reaches your evaluation target with the smallest adapter.

### 10.3 Performance recommendations

Compare LoRA against full fine-tuning on a representative task before committing to one approach for production use.

---

## 11. Real Company Usage

### 11.1 Google

Google Cloud's Vertex AI supervised tuning for Gemini models uses a parameter efficient method and lets you choose an adapter size rather than retraining the whole model.

### 11.2 OpenAI

OpenAI has not published which method its fine-tuning API uses. The original LoRA paper did run its largest experiments on OpenAI's GPT-3 175B.

### 11.3 Meta

Meta's torchtune library ships LoRA fine-tuning recipes for Llama models that run on a single GPU.

### 11.4 Apple

Apple's 2024 foundation model report describes task specific LoRA adapters that specialise one on device base model for different features.

### 11.5 Amazon

On AWS teams commonly train LoRA adapters with Hugging Face PEFT inside SageMaker training jobs and serve them with engines that support multiple adapters.

### 11.6 Microsoft

LoRA itself came from Microsoft researchers in the 2021 paper LoRA Low-Rank Adaptation of Large Language Models by Hu and colleagues.

### 11.7 Production architecture

A typical production system serves one large shared frozen model alongside many small task-specific LoRA adapters keeping storage and compute costs manageable.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Use LoRA to adapt a pretrained language model to a new task comparing it against full fine-tuning.

### 12.2 Step-by-step implementation

1. Load a pretrained model and freeze its original weights.
2. Add small trainable LoRA matrices using the PEFT library.
3. Train only the LoRA matrices on a task-specific dataset.
4. Compare performance training time and storage cost against a fully fine-tuned model.

### 12.3 Production-ready approach

A production-ready approach stores each task's LoRA adapter separately and loads the appropriate one alongside the shared frozen base model at serving time.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A frequent bug is a trainable percentage near 100 percent because the model was not wrapped with get_peft_model or some layers were unfrozen by hand. Another is a ValueError that the target modules were not found because the names differ by architecture such as c_attn in GPT-2 and q_proj and v_proj in Llama.

### 13.2 Debugging techniques

Print the trainable parameter count and print the model to see the real layer names before writing target_modules. If the loss does not move raise the learning rate or the rank and check that the labels are not all masked.

### 13.3 Monitoring

Monitor training speed and memory usage that should be noticeably lower than full fine-tuning when the setup is correct.

### 13.4 Logging

Log the rank target layers and base model version used for each trained LoRA adapter for reproducibility.

### 13.5 Security

Adapters can change model behaviour as much as a full fine-tune including removing safety behaviour so only load adapters from trusted sources and evaluate them before serving. Store them in safetensors format rather than pickle files.

### 13.6 Cost optimization

Sharing one frozen base model across many small LoRA adapters dramatically reduces both training and storage costs compared to full fine-tuning.

---

## 14. Summary

### 14.1 Key takeaways

- LoRA adds small trainable matrices to a frozen pretrained model.
- It dramatically reduces trainable parameters compared to full fine-tuning.
- It allows one shared frozen model to serve many tasks through separate small adapters.

### 14.2 Important points to remember

- The update is (alpha / r) B A with B starting at zero.
- Trainable count per matrix is r times (d + k).
- Merging removes any inference overhead.
- The next lesson covers QLoRA which trains LoRA adapters on a 4 bit quantised base model.

### 14.3 Quick revision

LoRA adds small trainable matrices to a frozen pretrained model training only these additions to dramatically reduce fine-tuning cost. The next lesson covers QLoRA that applies this same low-rank idea to an even more compressed version of the model for further savings.

