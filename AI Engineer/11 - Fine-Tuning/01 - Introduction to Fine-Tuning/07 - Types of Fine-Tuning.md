# Types of Fine-Tuning

*AI Engineer › Fine-Tuning › Introduction to Fine-Tuning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/types-of-fine-tuning

The previous lesson covered transfer learning which is the idea behind all fine-tuning. This lesson maps out the main types of fine-tuning you will meet in the rest of this course. They differ along two axes: how many weights you train and what kind of data and signal you train on.

![Types of fine-tuning branching into full fine-tuning parameter efficient fine-tuning and alignment tuning](../images/types-of-fine-tuning/1785846342245-344458452.png)

*This is exactly the landscape of fine-tuning types this course will explore in depth each suited to a different situation.*

---

## 1. Introduction

### 1.1 What is it?

By weights trained there is full fine-tuning which updates every parameter and parameter efficient fine-tuning or PEFT which freezes the model and trains a small number of new or selected weights such as LoRA adapters. By training signal there is supervised fine-tuning on input and output pairs and preference or alignment tuning on which of two answers is better and continued pretraining on raw domain text.

### 1.2 Why does it exist?

These types exist because teams face very different limits. A lab with a GPU cluster can afford full fine-tuning of a large model. A startup with one 24 GB GPU cannot. A chatbot that already follows instructions may only need preference tuning to sound safer and more helpful.

### 1.3 Why should you learn it?

If you know only one method you will force it onto every problem. Knowing the map lets you match the method to the goal and the budget and it tells you which later module in this course goes deeper into each one.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of upgrading a flat in Mumbai. Full renovation changes every wall and costs the most. Fitting modular furniture changes how the flat works without touching the walls and you can take it out later. That is like PEFT. Hiring a stylist who shows you two layouts and lets you pick the better one again and again is like preference tuning.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants a Hindi customer support model based on an 8 billion parameter LLM. Full fine-tuning with the Adam optimizer needs well over 100 GB of GPU memory which means several high end GPUs. With LoRA on a 4 bit quantised model the same job fits on a single 24 GB GPU. Knowing the types turns an impossible plan into an affordable one.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Transfer learning explained why starting from pretrained weights works. This lesson lists the practical ways to do that starting point adaptation for LLMs so the later modules on SFT and PEFT and LoRA and alignment fit into one picture.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Full fine-tuning | Updating every parameter of the model |
| PEFT | Parameter efficient fine-tuning: freezing the base model and training a small set of extra or chosen weights |
| LoRA | A PEFT method that adds two small low rank matrices next to chosen weight matrices and trains only those |
| QLoRA | LoRA applied on top of a base model loaded in 4 bit precision to save memory |
| Prompt tuning | A PEFT method that learns a few soft prompt vectors added in front of the input |
| SFT | Supervised fine-tuning on input and ideal output pairs. Instruction tuning is SFT on instruction and response data |
| Preference tuning | Training on pairs of better and worse answers using methods such as RLHF with PPO or DPO |
| Continued pretraining | More next token training on raw domain text such as medical papers before or instead of SFT |

### 3.2 Fundamental principles

Full fine-tuning gives the most freedom but its memory cost is huge. With Adam in mixed precision a common rule of thumb is about 16 bytes per parameter for weights and gradients and optimizer states before counting activations. That is roughly 112 GB for a 7 billion parameter model. LoRA trains well under one percent of the weights so gradients and optimizer states shrink to almost nothing and often reaches quality close to full fine-tuning.

![Full fine-tuning offering maximum flexibility at maximum cost compared with parameter efficient fine-tuning being much cheaper and still effective](../images/types-of-fine-tuning/1785846344436-624639274.png)

*This comparison is exactly why parameter efficient techniques have become so popular they capture most of the benefit at a fraction of the cost.*

### 3.3 Important components

- How much is trained: all weights or a small PEFT add on such as LoRA or adapters or soft prompts.
- What signal is used: raw text for continued pretraining or labelled pairs for SFT or preference pairs for alignment.
- How broad the goal is: one task such as classification or many tasks at once in multi task tuning.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Name the goal: new domain knowledge and vocabulary or a new task and format or better preferences such as tone and safety.
> - Domain vocabulary with lots of raw text points to continued pretraining.
> - A clear input to output task with good examples points to SFT.
> - Choosing between acceptable answers points to preference tuning such as DPO after SFT.
> - Then pick how much to train: PEFT by default and full fine-tuning only when budget and need justify it.

### 4.2 Internal processing

The goal decides the training signal and the budget decides how many weights you train. The two choices are independent. You can run SFT with LoRA or DPO with LoRA or SFT with full fine-tuning.

![An adaptation goal determining fine-tuning type whether behavior change through SFT or preference alignment through RLHF or DPO](../images/types-of-fine-tuning/1785846346122-830452213.png)

*This flow is exactly how the right type of fine-tuning gets chosen in practice based on what the goal actually is.*

### 4.3 Data flow

Scope is a third dimension. Task specific tuning trains on one task such as intent classification and is very strong at it. Multi task tuning mixes many tasks in one training set and keeps the model general. Google's FLAN work showed that instruction tuning on many tasks improves performance on unseen tasks.

![Task specific fine-tuning as a narrow single-task focus compared with multi-task fine-tuning covering several tasks at once](../images/types-of-fine-tuning/1785846347989-973627889.png)

*This is exactly another dimension along which fine-tuning types vary not just how much is updated but how broad the resulting skill actually is.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In practice a modern chat model goes through several of these in sequence: pretraining then SFT on instructions then preference tuning. Your own project usually adds one more SFT or DPO step on top of an open instruct model often with LoRA.

![A base model with a fine-tuning type selected trained accordingly producing a model matching that type's goal](../images/types-of-fine-tuning/1785846349825-662676277.png)

*This end-to-end view is exactly how the choice of fine-tuning type fits within the broader model development lifecycle covered throughout this course.*

### 5.2 Component interaction

- The next lesson covers the fine-tuning workflow which applies to whichever type you choose.
- The Supervised Fine-Tuning and Parameter-Efficient Fine-Tuning and LoRA and QLoRA modules later in this course go deep into SFT and PEFT.
- The Alignment Training module later in this course covers reward models and PPO and ORPO and KTO and other preference methods.

### 5.3 Scalability considerations

PEFT scales to very large models on modest hardware. The QLoRA paper fine-tuned a 65 billion parameter model on a single 48 GB GPU. It also lets you keep one base model in memory and swap many small adapters for different customers or tasks.

### 5.4 Where it fits in production

Most teams today fine-tune open models with LoRA or QLoRA for SFT and sometimes DPO. Full fine-tuning is used mainly by model labs or for smaller models where memory is not a problem.

---

## 6. Examples

### 6.1 Beginner example

A student fine-tunes a 1 billion parameter model on 2,000 question and answer pairs from their college notes using LoRA on a free Colab GPU. That is SFT with PEFT.

### 6.2 Intermediate example

A company has an SFT model that answers correctly but sounds robotic. Reviewers pick the better of two answers for 5,000 prompts and the team runs DPO with LoRA so the model learns the preferred tone.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A SaaS company serves 40 enterprise customers from one base model. Each customer gets its own LoRA adapter of a few tens of megabytes trained on their tickets. The serving system loads the right adapter per request so one GPU fleet serves all 40 custom models.

---

## 7. Code Implementation

### 7.1 Complete implementation

The runnable example below builds a tiny GPT-2 style model from a config with no download and counts trainable parameters for full fine-tuning and for two PEFT methods from the Hugging Face peft library.

```python
import torch
from transformers import GPT2Config, GPT2LMHeadModel
from peft import LoraConfig, PromptTuningConfig, TaskType, get_peft_model

torch.manual_seed(0)
config = GPT2Config(n_layer=4, n_head=4, n_embd=256, vocab_size=8000, n_positions=256, bos_token_id=0, eos_token_id=0)


def count(model):
    trainable = sum(p.numel() for p in model.parameters() if p.requires_grad)
    total = sum(p.numel() for p in model.parameters())
    return trainable, total


def report(name, model):
    trainable, total = count(model)
    print(f"{name:<16} trainable {trainable:>9,} of {total:>9,} ({100 * trainable / total:.2f}%)")


full = GPT2LMHeadModel(config)
report("Full", full)

lora = get_peft_model(
    GPT2LMHeadModel(config),
    LoraConfig(task_type=TaskType.CAUSAL_LM, r=8, lora_alpha=16, target_modules=["c_attn"], fan_in_fan_out=True),
)
report("LoRA r=8", lora)

prompt = get_peft_model(
    GPT2LMHeadModel(config),
    PromptTuningConfig(task_type=TaskType.CAUSAL_LM, num_virtual_tokens=20),
)
report("Prompt tuning", prompt)
```

```text
Full             trainable 5,273,088 of 5,273,088 (100.00%)
LoRA r=8         trainable    32,768 of 5,305,856 (0.62%)
Prompt tuning    trainable     5,120 of 5,278,208 (0.10%)
```

### 7.2 Code explanation

- GPT2Config builds a small 4 layer model so the script runs in seconds on a laptop. The same calls work on real models loaded with from_pretrained.
- LoraConfig with r=8 adds two matrices of shape 256 by 8 and 8 by 768 to each c_attn layer. That is 8,192 weights per layer and 32,768 across 4 layers.
- fan_in_fan_out=True is needed for GPT-2 because its c_attn layer stores the weight matrix transposed.
- PromptTuningConfig with 20 virtual tokens learns 20 vectors of size 256 which is 5,120 weights.
- On a real 7 billion parameter model LoRA usually trains well under one percent of the weights just as here.

### 7.3 Best coding practices

- Call print_trainable_parameters on a PEFT model to confirm that only the adapter is trainable.
- Start with LoRA on the attention projection layers and a small rank such as 8 or 16 and only increase it if quality falls short.
- Keep the type of training signal matched to the data you actually have.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face PEFT for LoRA and prompt tuning and prefix tuning and IA3 and other methods.
- Hugging Face TRL for SFTTrainer and DPOTrainer and other preference tuning trainers.
- bitsandbytes for loading models in 4 bit or 8 bit for QLoRA.

### 8.2 Frameworks

Frameworks such as Axolotl and LLaMA-Factory and Unsloth wrap these libraries so you can switch between full fine-tuning and LoRA and QLoRA or between SFT and DPO by editing a config file. Each has its own lesson in the Fine-Tuning Frameworks module.

### 8.3 Tools

Hosted options include the OpenAI fine-tuning API which supports supervised and preference fine-tuning and cloud platforms such as Vertex AI and Amazon Bedrock and Azure AI Foundry which run tuning jobs for you.

### 8.4 When to use each

| Goal | Training signal | Typical method |
|---|---|---|
| Learn domain vocabulary | Raw domain text | Continued pretraining often with LoRA |
| Follow a task or format | Input and output pairs | SFT with LoRA or QLoRA |
| Prefer better answers | Better and worse answer pairs | DPO or RLHF after SFT |
| Maximum quality and big budget | Any of the above | Full fine-tuning |

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Having several types lets you match the method to the goal and the hardware.
- PEFT makes fine-tuning large models possible on one GPU and produces small adapter files.
- Preference tuning improves qualities like tone and helpfulness that are hard to write as single correct answers.

### 9.2 Drawbacks

- The names overlap and confuse beginners such as instruction tuning being a kind of SFT.
- PEFT can fall slightly short of full fine-tuning on hard tasks.
- Preference tuning needs carefully collected comparison data and can make a model worse if the data is noisy.

### 9.3 Trade-offs

Each type trades cost and flexibility and data needs differently. No type is best everywhere which is why the goal and the budget must be stated before choosing.

### 9.4 Common mistakes

- Choosing full fine-tuning by habit and running out of GPU memory.
- Running DPO on a base model that was never instruction tuned.
- Using SFT to teach facts that change often instead of RAG.

---

## 10. Best Practices

### 10.1 Industry standards

The usual default today is SFT with LoRA or QLoRA on an open instruct model with DPO added when preference data is available.

### 10.2 Optimization techniques

Write the goal and the training signal and the hardware budget on one line before starting. It makes the choice of type almost automatic.

### 10.3 Performance recommendations

Benchmark LoRA against full fine-tuning on a small model first if you are unsure. If LoRA is within a point or two of the full run it is usually the better deal.

---

## 11. Real Company Usage

### 11.1 Google

Google researchers introduced prompt tuning in 2021 and the FLAN instruction tuning work which showed that tuning on many instruction tasks improves results on unseen tasks.

### 11.2 OpenAI

OpenAI's InstructGPT paper in 2022 described SFT followed by RLHF with PPO. Today the OpenAI fine-tuning API offers supervised fine-tuning and direct preference optimisation and reinforcement fine-tuning for some models.

### 11.3 Meta

Meta's Llama 2 chat models were trained with SFT followed by RLHF and the Llama 3 paper describes SFT combined with rejection sampling and DPO for post training.

### 11.4 Hugging Face

Hugging Face maintains the open source PEFT and TRL libraries which are among the most widely used tools for LoRA and QLoRA and SFT and DPO on open models.

### 11.5 Amazon

Amazon Bedrock supports both fine-tuning and continued pre-training as model customisation options for supported models.

### 11.6 Microsoft

Microsoft researchers introduced LoRA in 2021. It has since become the most common parameter efficient fine-tuning method for large language models.

### 11.7 Production architecture

A typical production system keeps one base model and stores many LoRA adapters each with its training type and data version and evaluation results.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a comparison table for one small model that shows trainable parameters and adapter file size and training time for full fine-tuning and LoRA and prompt tuning.

### 12.2 Step-by-step implementation

1. Start from the code above and add a prefix tuning config and an IA3 config from peft.
2. For each method record trainable parameters and the size of the saved adapter with save_pretrained.
3. Train each for a few steps on a tiny text dataset and record time per step.
4. Summarise which method you would pick for a 24 GB GPU and why.

### 12.3 Production-ready approach

A production ready approach records the fine-tuning type and its config and the base model version for every model so results can be reproduced and adapters can be matched to the right base.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a LoRA config whose target_modules names do not exist in the model. Recent versions of peft raise an error but always check the trainable parameter count to be sure training touches what you intended.

### 13.2 Debugging techniques

When fine-tuning runs out of memory try in this order: smaller batch with gradient accumulation then gradient checkpointing then LoRA then QLoRA.

### 13.3 Monitoring

Track GPU memory and loss and evaluation score during training. A loss that drops while the evaluation score falls is a sign of overfitting the training set.

### 13.4 Logging

Log the type and rank and target modules and learning rate and data version for every run.

### 13.5 Security

Every type stores something from the training data in its weights so apply the same data privacy rules to a small adapter as to a full model.

### 13.6 Cost optimization

Picking PEFT over full fine-tuning is often the single biggest cost saving in a fine-tuning project because it shrinks GPU needs and storage.

---

## 14. Summary

### 14.1 Key takeaways

- Types differ by how many weights are trained and by the training signal used.
- Full fine-tuning trains everything while PEFT methods such as LoRA train a tiny fraction.
- SFT learns from ideal answers and preference tuning learns from better versus worse answers.

### 14.2 Important points to remember

- Default to SFT with LoRA or QLoRA unless a need justifies more.
- Add preference tuning such as DPO after SFT when you have comparison data.
- The next lesson covers the fine-tuning workflow.

### 14.3 Quick revision

Fine-tuning types vary in how much of the model is trained and in what signal it learns from. PEFT with SFT is the common default with preference tuning added on top and full fine-tuning kept for big budgets. The next lesson covers the fine-tuning workflow.

