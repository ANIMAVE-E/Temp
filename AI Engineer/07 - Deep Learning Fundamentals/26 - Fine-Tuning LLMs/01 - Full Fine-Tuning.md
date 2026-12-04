# Full Fine-Tuning

*AI Engineer › Deep Learning Fundamentals › Fine-Tuning LLMs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/full-fine-tuning

The previous module covered large language models and how they generate text one token at a time. This module covers fine-tuning LLMs which means adapting a pretrained model to your own task or data. This lesson introduces full fine-tuning the most direct way to adapt a large language model.

![A pretrained model with every single parameter updated fully adapted but expensive](../images/full-fine-tuning/1785844179831-285022954.png)

*This is exactly what full fine-tuning does: it updates every parameter in the model giving maximum flexibility at maximum cost.*

---

## 1. Introduction

### 1.1 What is it?

Full fine-tuning takes a pretrained language model and keeps training it on a smaller task specific dataset while updating every single weight. For a causal LLM the training objective is usually the same next token prediction loss used in pretraining but computed on your examples such as support chats legal summaries or code in your company's style.

### 1.2 Why does it exist?

Prompting alone cannot always teach a model a new output format a domain vocabulary or a consistent tone. Updating all weights gives the model the most freedom to change its behaviour and it is the method that was used to turn base models into the first instruction following chat models such as FLAN and Llama 2-Chat.

### 1.3 Why should you learn it?

Full fine-tuning is the baseline that every other method in this module is measured against. LoRA QLoRA prefix tuning and prompt tuning all exist to get close to its quality while training far fewer parameters. You need to know what it costs to judge when those cheaper methods are worth it.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Renovating an entire house not just one room gives the most complete control over the final result though it takes far more time and resources. Full fine-tuning works the same way updating the entire model for maximum adaptation at a higher cost.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team needs the absolute best possible performance on a critical task and has the compute budget to support it. Full fine-tuning gives them the most complete adaptation updating every part of the model for the target task.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without full fine-tuning as an option teams needing maximum possible task performance would have no way to fully adapt every part of a large language model.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Full fine-tuning | Continuing training of a pretrained model while updating every weight |
| Trainable parameters | The weights that receive gradients and change during training. In full fine-tuning this is 100 percent |
| Optimizer states | Extra numbers the optimizer keeps per weight. Adam keeps two so they cost twice the memory of the weights in fp32 |
| Catastrophic forgetting | Loss of general abilities the model had before because fine-tuning overwrote useful weights |
| Parameter efficient fine-tuning | An alternative covered in the earlier Transfer Learning module that trains only a small number of weights |

### 3.2 Fundamental principles

A pretrained LLM has every weight in the model updated during full fine-tuning. This produces a fully adapted model for the task.

![A pretrained LLM having every weight in the model updated producing a fully adapted model for the task](../images/full-fine-tuning/1785775892695-491238261.png)

*This complete weight update is exactly what distinguishes full fine-tuning from the more selective techniques covered later in this module.*

### 3.3 Important components

- A pretrained large language model providing the starting point.
- A task-specific dataset used to guide the full adaptation.
- An optimizer that updates every single weight in the model.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Load a pretrained large language model as the starting point.
> - Prepare a task-specific dataset for fine-tuning.
> - Train the model on this dataset updating every weight through standard backpropagation.
> - Save the fully adapted model ready for the target task.

### 4.2 Internal processing

Internally it is the same training loop you saw in the earlier fine-tuning lesson. A batch goes forward the loss is computed backpropagation produces a gradient for every weight and the optimizer such as AdamW updates every weight. The difference at LLM scale is memory. For each weight you store the weight itself its gradient and the optimizer states. With mixed precision and AdamW this is about 16 bytes per parameter before counting activations.

### 4.3 Data flow

Training examples are tokenised and batched. Each batch flows forward through all layers then gradients flow backward through all layers and every weight is updated. After training the whole model is saved as a new checkpoint the same size as the original.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

For a small model full fine-tuning is manageable. For a huge LLM full fine-tuning becomes very expensive. Compute cost scales with model size.

![A small model making full fine-tuning manageable and a huge LLM making full fine-tuning very expensive with compute cost scaling with model size](../images/full-fine-tuning/1785775894154-902553088.png)

*This scaling cost is exactly why the parameter efficient techniques covered later in this module became so important for very large models.*

### 5.2 Component interaction

- Full fine-tuning directly extends the fine-tuning concept covered in an earlier module now applied to large language models.
- LoRA covered in the next lesson offers a much cheaper alternative for adapting the same models.
- Instruction tuning and RLHF covered later in this module often build on top of a fully or partially fine-tuned base.

### 5.3 Scalability considerations

Memory grows linearly with parameter count and the multiplier is large. A 7B model needs about 14 GB just to run in bf16 but about 112 GB for full fine-tuning before activations. That is why full fine-tuning of large models uses several GPUs with sharding tools such as DeepSpeed ZeRO or PyTorch FSDP which split weights gradients and optimizer states across devices.

### 5.4 Where it fits in production

Full fine-tuning is used by model builders who produce new base or chat models and by teams with large datasets and multi GPU budgets. Most product teams start with prompting then try LoRA or QLoRA and move to full fine-tuning only if evaluation shows a clear gap.

---

## 6. Examples

### 6.1 Beginner example

Before you fine-tune anything estimate the memory. This calculator uses the common rule of 16 bytes per parameter for mixed precision training with Adam. That is 2 bytes for bf16 weights 2 for gradients 4 for an fp32 master copy and 8 for Adam's two moment estimates.

```python
def full_finetune_memory_gb(num_params):
    weights = 2 * num_params
    gradients = 2 * num_params
    fp32_master_weights = 4 * num_params
    adam_states = 8 * num_params
    return (weights + gradients + fp32_master_weights + adam_states) / 1e9

def inference_memory_gb(num_params):
    return 2 * num_params / 1e9

for name, params in [("GPT-2 small", 124e6), ("7B model", 7e9), ("70B model", 70e9)]:
    print(f"{name}: inference ~{inference_memory_gb(params):,.1f} GB, "
          f"full fine-tuning ~{full_finetune_memory_gb(params):,.1f} GB before activations")
```

```text
GPT-2 small: inference ~0.2 GB, full fine-tuning ~2.0 GB before activations
7B model: inference ~14.0 GB, full fine-tuning ~112.0 GB before activations
70B model: inference ~140.0 GB, full fine-tuning ~1,120.0 GB before activations
```

A 7B model that runs comfortably on one 24 GB GPU needs more than an 80 GB GPU can hold for full fine-tuning. Activations add more on top and grow with batch size and sequence length.

### 6.2 Intermediate example

Here is where that 16 bytes per parameter goes for a 7B model. Knowing the breakdown tells you which trick saves what.

| Component | Bytes per parameter | Memory for 7B | How to reduce it |
|---|---|---|---|
| Weights in bf16 | 2 | 14 GB | Shard across GPUs with FSDP or ZeRO 3 |
| Gradients in bf16 | 2 | 14 GB | Shard with ZeRO 2 or FSDP |
| fp32 master weights | 4 | 28 GB | Shard with ZeRO 1 or keep training in pure bf16 |
| Adam first and second moments | 8 | 56 GB | Shard or use an 8 bit optimizer |
| Total before activations | 16 | 112 GB | Or switch to LoRA or QLoRA from the next lessons |

Activations are separate and are reduced with gradient checkpointing which recomputes them during the backward pass instead of storing them. Parameter efficient methods attack the biggest rows because frozen weights need no gradients and no optimizer states.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Stanford's Alpaca project in 2023 fully fine-tuned Meta's LLaMA 7B on 52 thousand instruction examples. The team reported that training took about three hours on eight 80 GB A100 GPUs which shows that even a 7B full fine-tune needs several data centre GPUs working together.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example that fully fine-tunes GPT-2 small on a tiny set of customer support chats. It is small enough to run on a laptop and shows every piece a real run needs including the dataset tokenisation and the data collator.

```python
import torch
from datasets import Dataset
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
model = AutoModelForCausalLM.from_pretrained("gpt2")

texts = [
    "Customer: Where is my order? Agent: Please share your order ID and I will check the status for you.",
    "Customer: I want to return a product. Agent: You can start a return from My Orders within 7 days of delivery.",
    "Customer: My payment failed. Agent: Any amount debited will be refunded to your account in 5 to 7 working days.",
    "Customer: Can I change my delivery address? Agent: Yes you can change it from My Orders before the item is shipped.",
] * 8

dataset = Dataset.from_dict({"text": texts}).map(
    lambda batch: tokenizer(batch["text"], truncation=True, max_length=48),
    batched=True,
    remove_columns=["text"],
)

trainable = sum(p.numel() for p in model.parameters() if p.requires_grad)
total = sum(p.numel() for p in model.parameters())
print(f"trainable parameters: {trainable:,} of {total:,} ({100 * trainable / total:.0f}%)")

args = TrainingArguments(
    output_dir="./gpt2-support-full-ft",
    learning_rate=5e-5,
    num_train_epochs=2,
    per_device_train_batch_size=8,
    logging_steps=2,
    save_strategy="no",
    report_to="none",
)

trainer = Trainer(
    model=model,
    args=args,
    train_dataset=dataset,
    data_collator=DataCollatorForLanguageModeling(tokenizer=tokenizer, mlm=False),
)
result = trainer.train()
print(f"final training loss: {result.training_loss:.3f}")

model.eval()
inputs = tokenizer("Customer: Where is my order? Agent:", return_tensors="pt")
output_ids = model.generate(**inputs, max_new_tokens=20, do_sample=False, pad_token_id=tokenizer.eos_token_id)
print(tokenizer.decode(output_ids[0], skip_special_tokens=True))
```

One run printed the following summary lines. Loss values change slightly across hardware and library versions.

```text
trainable parameters: 124,439,808 of 124,439,808 (100%)
final training loss: 2.465
Customer: Where is my order? Agent: Please enter your order number. Agent: Please enter your order number. Agent: Please enter your order
```

### 7.2 Code explanation

- GPT-2 has no padding token so tokenizer.pad_token is set to the end of text token before batching.
- Dataset.from_dict and map turn the raw texts into token ids. The earlier version of this code used a train_dataset that was never defined.
- DataCollatorForLanguageModeling with mlm=False pads each batch and copies input_ids into labels which gives the next token prediction loss.
- The parameter count line confirms that 100 percent of the weights are trainable which is what makes this full fine-tuning.
- save_strategy="no" and report_to="none" keep the demo from writing checkpoints or contacting tracking services.
- After only eight steps the model already answers in the support format although it repeats itself. A real run needs far more and more varied data.

### 7.3 Best coding practices

- Estimate memory first with the 16 bytes per parameter rule and plan the GPUs before you start.
- Use a small learning rate such as 1e-5 to 5e-5 with warmup to avoid damaging pretrained knowledge.
- Turn on bf16 and gradient checkpointing on supported GPUs.
- Keep a held out evaluation set and a general benchmark to catch catastrophic forgetting.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers Trainer for single and multi GPU training loops.
- Hugging Face TRL whose SFTTrainer handles chat formatted supervised fine-tuning.
- DeepSpeed from Microsoft and PyTorch FSDP for sharding weights gradients and optimizer states across GPUs.
- Hugging Face Accelerate for launching the same script on one or many devices.

### 8.2 Frameworks

Large full fine-tunes run on distributed training stacks such as DeepSpeed ZeRO PyTorch FSDP or Megatron style tensor parallelism. Tools such as Axolotl and LLaMA-Factory wrap these with config files so a run can be described without writing a training loop.

### 8.3 Tools

Experiment trackers such as Weights and Biases MLflow or TensorBoard record loss learning rate and GPU memory for every run. GPU monitoring with nvidia-smi shows whether you are close to running out of memory.

### 8.4 When to use each

Use full fine-tuning when you have a large dataset multi GPU budget and evaluation shows LoRA cannot reach the quality you need. Use LoRA or QLoRA from the next two lessons when GPU memory is limited or when you need many task specific variants of one base model.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Gives the model the most complete freedom to adapt to a specific task.
- Often achieves the strongest possible task-specific performance.

### 9.2 Drawbacks

- Needs about 16 bytes per parameter plus activations so large models need several GPUs.
- Every task produces a full size copy of the model which is expensive to store and serve.
- Higher risk of catastrophic forgetting because all weights move.

### 9.3 Trade-offs

Full fine-tuning often achieves the best task performance but at a much higher compute and storage cost than the parameter efficient techniques covered later in this module.

### 9.4 Common mistakes

- Using full fine-tuning when a much cheaper parameter efficient approach would perform nearly as well.
- Underestimating the compute and memory resources needed for full fine-tuning a large model.

---

## 10. Best Practices

### 10.1 Industry standards

For most application teams the default path today is prompting then LoRA or QLoRA. Full fine-tuning is standard for labs that train base and chat models and for domains with very large private datasets.

### 10.2 Optimization techniques

Use bf16 mixed precision from the earlier mixed precision lesson and gradient checkpointing to cut activation memory. Use gradient accumulation to reach a large effective batch size with small per device batches. Shard training state with ZeRO or FSDP when one GPU is not enough.

### 10.3 Performance recommendations

Compare full fine-tuning against parameter efficient alternatives on a representative task before committing significant resources.

---

## 11. Real Company Usage

### 11.1 Google

Google's FLAN work in 2021 fine-tuned a 137 billion parameter pretrained model on a large collection of tasks phrased as instructions and showed big gains in zero shot performance on unseen tasks.

### 11.2 OpenAI

OpenAI offers a hosted fine-tuning API where customers upload examples and get a private fine-tuned version of a supported model. It does not say which weights are updated and the tuned model stays on OpenAI's servers.

### 11.3 Meta

Meta's Llama 2 paper describes supervised fine-tuning of the full model with a learning rate of 2e-5 for two epochs before the RLHF stage that produced Llama 2-Chat.

### 11.4 Stanford

Stanford's Alpaca fully fine-tuned LLaMA 7B on 52 thousand instruction examples in 2023 and released the training recipe which became a template for many later instruction tuned models.

### 11.5 Amazon

Amazon SageMaker training jobs are commonly used to run full fine-tuning of open models across multiple GPUs with distributed training libraries.

### 11.6 Microsoft

Microsoft built DeepSpeed and its ZeRO optimizer to split weights gradients and optimizer states across GPUs which is what makes full training and fine-tuning of very large models fit in memory.

### 11.7 Production architecture

A typical setup keeps the training data in versioned storage runs the full fine-tune as a distributed training job saves the full checkpoint to a model registry and serves it behind the same inference stack as the base model after it passes evaluation.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Fully fine-tune a small language model on a narrow task and measure its training time and resource usage.

### 12.2 Step-by-step implementation

1. Load a small pretrained language model.
2. Prepare a small task-specific dataset.
3. Fully fine-tune the model tracking training time and memory usage.
4. Evaluate the fully fine-tuned model's performance on the target task.

### 12.3 Production-ready approach

A production-ready approach carefully weighs full fine-tuning's performance benefits against its compute and storage costs before committing to it at scale.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are CUDA out of memory errors because optimizer states were not counted and a missing pad token that crashes batching. Another is training on prompts and answers without masking so the model also learns to imitate user messages when you only wanted it to learn the answers.

### 13.2 Debugging techniques

If a full fine-tuning run fails due to memory constraints consider techniques like gradient checkpointing or a parameter efficient alternative instead.

### 13.3 Monitoring

Monitor training loss and resource usage closely throughout a full fine-tuning run given its high compute cost.

### 13.4 Logging

Log the base model dataset and hyperparameters used for each full fine-tuning run for reproducibility.

### 13.5 Security

Every weight can absorb the training data so personal data or secrets in the dataset can later be reproduced by the model. Remove or mask sensitive fields before training and test the tuned model for leakage.

### 13.6 Cost optimization

Reserve full fine-tuning for cases where its performance benefit clearly justifies the significantly higher compute and storage cost.

---

## 14. Summary

### 14.1 Key takeaways

- Full fine-tuning updates every weight in a large language model.
- It often achieves the strongest possible task-specific performance.
- It requires significant compute and memory especially for very large models.

### 14.2 Important points to remember

- Full fine-tuning trains 100 percent of the weights.
- Plan for about 16 bytes per parameter with AdamW and mixed precision plus activations.
- Watch for catastrophic forgetting with a general evaluation set.
- The next lesson covers LoRA which freezes the model and trains small added matrices instead.

### 14.3 Quick revision

Full fine-tuning updates every weight in a large language model often achieving the strongest task performance but at significant compute and storage cost. The next lesson covers LoRA a much cheaper technique that updates only a small added set of weights instead.

