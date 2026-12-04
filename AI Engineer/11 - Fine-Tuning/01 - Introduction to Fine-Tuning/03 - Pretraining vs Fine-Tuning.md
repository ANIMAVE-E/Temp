# Pretraining vs Fine-Tuning

*AI Engineer › Fine-Tuning › Introduction to Fine-Tuning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/pretraining-vs-fine-tuning

The previous lesson covered why fine-tuning is worth doing and when it pays off. This lesson compares pretraining and fine-tuning and shows exactly how these two training stages differ in data objective and cost.

![A massive general dataset used for pretraining to build a base model then fine-tuning on a smaller dataset to produce a specialized model](../images/pretraining-vs-fine-tuning/1785845901023-563043515.png)

*This is exactly the relationship between pretraining and fine-tuning: pretraining builds broad general knowledge first and fine-tuning specializes it afterward.*

---

## 1. Introduction

### 1.1 What is it?

Pretraining is the first stage where a model learns broad general knowledge from a massive dataset of raw text. Its task is simple. Predict the next token again and again across trillions of tokens. Fine-tuning is the later stage. It starts from the pretrained weights and trains on a much smaller curated dataset such as question and answer pairs so the model learns a specific behaviour. For example Meta's Llama 3 8B was pretrained on over 15 trillion tokens. The Llama 3 8B Instruct chat model came from fine-tuning that base model on far less data.

### 1.2 Why does it exist?

This distinction exists because building general capability and specializing that capability are genuinely different problems best solved in separate stages.

### 1.3 Why should you learn it?

Understanding this distinction clarifies exactly what fine-tuning can and cannot do since it always builds on top of pretraining never replacing it.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Years of general schooling build broad foundational knowledge while a focused professional certification later builds specific specialized skill on top of that foundation. Pretraining and fine-tuning follow this same two-stage pattern.

### 2.2 Business problem

> 💡 **Business problem**
> 
> No company can realistically retrain a model's broad language understanding just to add one specialized skill. Splitting training into two stages solves this. Fine-tuning builds only the specialized skill and reuses the broad foundation that pretraining already paid for.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The previous lesson explained when to specialize a model. This lesson shows what that specialization builds on top of and why fine-tuning cannot replace pretraining.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Pretraining | Initial training on a massive general dataset by predicting the next token |
| Self-supervised learning | Learning where the labels come from the data itself such as the next word in a sentence so no human labelling is needed |
| Base model | The result of pretraining before any fine-tuning. It continues text but does not reliably follow instructions |
| Fine-tuning | Further training on a smaller task specific dataset |
| Supervised fine-tuning (SFT) | Fine-tuning on prompt and response pairs where only the response tokens count towards the loss |
| Continued pretraining | Extra pretraining of a base model on raw text from one domain or language before any task fine-tuning |

### 3.2 Fundamental principles

Pretraining uses massive data and massive compute and takes weeks or months. Fine-tuning uses small data and modest compute and takes hours or days.

![Pretraining needing massive data compute and time compared with fine-tuning needing far less of each](../images/pretraining-vs-fine-tuning/1785845902919-800087962.png)

*This scale difference is exactly why the two stages are treated so differently in practice one is a huge undertaking the other is comparatively lightweight.*

### 3.3 Important components

- Pretraining which is the foundational general-purpose stage.
- The base model which is the direct output of pretraining.
- Fine-tuning which is the specialization stage built on top of the base model.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Pretraining trains a model on a massive general dataset often scraped from a huge portion of the internet.
> - This produces a base model with broad general language ability.
> - Fine-tuning then trains this base model further on a much smaller task specific dataset.
> - The result is a model that is both broadly capable and specifically skilled.

### 4.2 Internal processing

Raw text from the internet books and code drives pretraining. It builds general language ability and produces a base model. Fine-tuning then specializes that base model.

![Raw internet text driving pretraining to build general ability producing a base model that fine-tuning specializes further](../images/pretraining-vs-fine-tuning/1785845904350-98939213.png)

*This flow is exactly the standard two-stage pattern behind essentially every modern large language model in production today.*

### 4.3 Data flow

Pretraining's goal is to learn language broadly. Fine-tuning's goal is to learn one specific task or behaviour well. These are two genuinely different objectives.

![Pretraining's goal of learning language broadly compared with fine-tuning's goal of learning a specific task well](../images/pretraining-vs-fine-tuning/1785845906016-46328052.png)

*This is exactly why the two stages need different data and different training approaches they are optimizing for different things.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Internet scale text drives pretraining to produce a base model that then goes through fine-tuning to produce a task specific model.

![Internet scale text driving pretraining into a base model then fine-tuning into a task specific model](../images/pretraining-vs-fine-tuning/1785845907629-746644935.png)

*This end-to-end view is exactly how these two stages fit together within the broader model development lifecycle covered throughout this course.*

### 5.2 Component interaction

- The next lesson covers fine-tuning versus prompt engineering comparing two different ways to adapt a model's behavior.
- This connects directly to what-is-fine-tuning covered earlier in this module clarifying exactly what fine-tuning builds on top of.
- It also connects to transfer-learning covered later in this module since this two-stage pattern is a specific common form of transfer learning.

### 5.3 Scalability considerations

The gap in scale is huge. Meta's model card reports about 1.3 million H100 GPU hours to pretrain Llama 3 8B. A typical fine-tune of the same model on a few tens of millions of tokens takes a few GPU hours. With parameter-efficient methods it can even run on a single consumer GPU.

### 5.4 Where it fits in production

Production teams almost never pretrain their own base model. They pick an existing one and fine-tune it for their specific needs. Continued pretraining on domain text is a middle path used when a domain or language is poorly covered by the base model.

---

## 6. Examples

### 6.1 Beginner example

Pretraining data needs no human labels. Every position in raw text gives a training target which is simply the next token. One sentence already gives many examples and trillions of tokens give the model its broad knowledge.

```python
raw_text = "the monsoon reaches kerala in june and covers india by july"
tokens = raw_text.split()

pairs = [(" ".join(tokens[:i]), tokens[i]) for i in range(1, len(tokens))]
for context, target in pairs[:4]:
    print(f"{context!r:<32} -> {target}")
print(len(pairs), "training targets from one sentence, no labels written by people")
```

```text
'the'                            -> monsoon
'the monsoon'                    -> reaches
'the monsoon reaches'            -> kerala
'the monsoon reaches kerala'     -> in
10 training targets from one sentence, no labels written by people
```

### 6.2 Intermediate example

Fine-tuning data is curated pairs of prompt and response. During supervised fine-tuning the prompt tokens are masked with the label -100 so the loss counts only the response tokens. The model learns to answer and not to repeat questions.

```python
import torch

vocab = {w: i for i, w in enumerate("<q> <a> when does monsoon reach kerala in june early".split())}
prompt = "<q> when does monsoon reach kerala <a>".split()
answer = "in early june".split()

input_ids = torch.tensor([vocab[w] for w in prompt + answer])
labels = input_ids.clone()
labels[: len(prompt)] = -100
print("input_ids:", input_ids.tolist())
print("labels:   ", labels.tolist())

torch.manual_seed(0)
logits = torch.randn(len(input_ids) - 1, len(vocab))
loss = torch.nn.functional.cross_entropy(logits, labels[1:], ignore_index=-100)
counted = (labels[1:] != -100).sum().item()
print(f"loss is computed on {counted} of {len(input_ids) - 1} positions: {loss.item():.3f}")
```

```text
input_ids: [0, 2, 3, 4, 5, 6, 1, 7, 9, 8]
labels:    [-100, -100, -100, -100, -100, -100, -100, 7, 9, 8]
loss is computed on 3 of 9 positions: 2.723
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Most AI products start from an open or hosted base model such as Llama Gemma or Mistral. They spend their own budget only on fine-tuning that model on proprietary data and leave pretraining to the labs.

---

## 7. Code Implementation

### 7.1 Complete implementation

The clearest way to see the difference is compute. A common rule of thumb says training costs about 6 floating point operations per parameter per token. The script below uses it to compare pretraining an 8 billion parameter model with fine-tuning the same model. It assumes one H100 GPU running at 40 percent of its peak speed.

```python
from dataclasses import dataclass

GPU_FLOPS_PER_SEC = 989e12 * 0.4

@dataclass
class Stage:
    name: str
    params: float
    tokens: float
    epochs: int
    data: str
    labels: str

    def flops(self):
        return 6 * self.params * self.tokens * self.epochs

    def gpu_hours(self):
        return self.flops() / GPU_FLOPS_PER_SEC / 3600

stages = [
    Stage("pretraining", 8e9, 15e12, 1, "raw web, books and code", "none, next token is the label"),
    Stage("fine-tuning", 8e9, 10e6, 3, "20,000 curated chat examples", "written or reviewed by people"),
]

for s in stages:
    print(f"{s.name:<12} tokens seen {s.tokens * s.epochs:.1e}  compute {s.flops():.1e} FLOPs  about {s.gpu_hours():,.1f} GPU hours")
    print(f"{'':<12} data: {s.data}; labels: {s.labels}")

ratio = stages[0].flops() / stages[1].flops()
print(f"pretraining needs about {ratio:,.0f} times the compute of this fine-tune")
```

```text
pretraining  tokens seen 1.5e+13  compute 7.2e+23 FLOPs  about 505,561.2 GPU hours
             data: raw web, books and code; labels: none, next token is the label
fine-tuning  tokens seen 3.0e+07  compute 1.4e+18 FLOPs  about 1.0 GPU hours
             data: 20,000 curated chat examples; labels: written or reviewed by people
pretraining needs about 500,000 times the compute of this fine-tune
```

### 7.2 Code explanation

- flops uses the 6 times parameters times tokens approximation for one forward and backward pass over every token.
- Pretraining sees 15 trillion tokens once. The fine-tune sees 10 million tokens three times which is roughly 20,000 chat examples of 500 tokens each.
- The estimate of about half a million GPU hours for pretraining is the right order of magnitude. Meta reported about 1.3 million because real runs lose time to communication restarts and lower utilization.
- The same model needs about 500,000 times less compute to fine-tune. That is why almost every team fine-tunes and almost none pretrain.
- The data and labels lines show the other key difference. Pretraining needs no human labels while fine-tuning data is curated by people.

### 7.3 Best coding practices

- Never attempt to replicate pretraining from scratch unless you genuinely have the resources of a major lab.
- Always treat fine-tuning as building on an existing base model not as a replacement for pretraining.
- Pick a base or instruct checkpoint deliberately. Instruct models already follow instructions and usually need less data.
- Mask prompt tokens during supervised fine-tuning so the model learns from responses only.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The Hugging Face Hub for downloading pretrained base and instruct checkpoints.
- Hugging Face Transformers PEFT and TRL for the fine-tuning stage.

### 8.2 Frameworks

Pretraining at scale uses distributed training frameworks such as Megatron-LM DeepSpeed and PyTorch FSDP across thousands of GPUs. Fine-tuning usually needs one GPU or a single machine.

### 8.3 Tools

Model cards list the training data cut-off context length licence and intended use of a base model. Read them before choosing one to fine-tune.

### 8.4 When to use each

Use an existing pretrained base model for virtually all practical work reserving actual pretraining for organizations with massive dedicated resources.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Separating pretraining and fine-tuning lets most teams skip the massive cost of pretraining entirely.
- Fine-tuning can reuse the same base model across many different specialized tasks.

### 9.2 Drawbacks

- Fine-tuning is fundamentally limited by whatever the base model already learned during pretraining.
- A base model with a poor foundation cannot be fully fixed through fine-tuning alone.

### 9.3 Trade-offs

This two-stage approach trades the enormous cost of pretraining for the much smaller more accessible cost of fine-tuning.

### 9.4 Common mistakes

- Confusing fine-tuning with pretraining and expecting fine-tuning to teach genuinely new broad capabilities.
- Choosing a poorly suited base model and expecting fine-tuning alone to compensate.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice always builds on an existing well-regarded pretrained base model rather than training from scratch.

### 10.2 Optimization techniques

Choose a base model whose pretraining data and capabilities already align closely with the target task.

### 10.3 Performance recommendations

Evaluate a base model's general capability before fine-tuning since fine-tuning cannot fully fix a fundamentally weak foundation.

---

## 11. Real Company Usage

### 11.1 Meta Llama 3

Meta pretrained Llama 3 on over 15 trillion tokens and released both base and Instruct versions. The Instruct models are the base models after supervised fine-tuning and preference training.

### 11.2 OpenAI GPT-4

OpenAI's GPT-4 technical report describes a model pretrained to predict the next token and then fine-tuned with reinforcement learning from human feedback. This is the same two stage pattern.

### 11.3 Google Gemma

Google releases each Gemma model as a pretrained checkpoint and an instruction tuned checkpoint. Developers can fine-tune either one for their own task.

### 11.4 Mistral AI

Mistral AI released Mistral 7B as a base model together with Mistral 7B Instruct which was fine-tuned on public instruction datasets to show how easily the base model adapts.

### 11.5 Sarvam-1

Sarvam AI pretrained Sarvam-1 from scratch in 2024 as a small model for Indian languages and English. It is a rare example of a company choosing pretraining because existing base models covered Indian languages poorly.

### 11.6 Hugging Face model naming

On the Hugging Face Hub most model families publish separate base and instruct or chat checkpoints. The name tells you which training stage the weights come from.

### 11.7 Production architecture

A typical production system starts from a carefully chosen pretrained base model and invests its resources specifically in the fine-tuning stage.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Turn a small raw text corpus into pretraining examples and a small set of question and answer pairs into fine-tuning examples. Then compare the data labels and compute each stage needs.

### 12.2 Step-by-step implementation

1. Split a paragraph of raw text into next token training pairs.
2. Build prompt and response pairs and mask the prompt tokens with -100.
3. Use the 6 times parameters times tokens rule to estimate compute for both stages for a model size you choose.
4. Write down which stage would fix a model that knows the facts but answers in the wrong format and which would fix a model that does not know a language at all.

### 12.3 Production-ready approach

A production-ready approach carefully selects an existing pretrained base model then invests its actual resources in a well-targeted fine-tuning stage.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is expecting fine-tuning to teach a base model a language or a large body of knowledge it never saw in pretraining. Another is training on full prompt and response sequences without masking so the model learns to repeat user prompts.

### 13.2 Debugging techniques

When a fine-tuned model still performs poorly check whether the underlying base model was ever actually suited to the task.

### 13.3 Monitoring

Track both base model capability and fine-tuned task performance separately to understand where any weakness actually comes from.

### 13.4 Logging

Log exactly which base model and pretraining details underlie every fine-tuned model for future reference.

### 13.5 Security

Check the base model's licence and what its card says about pretraining data before building on it. Some licences restrict commercial use and some datasets carry known quality or bias issues that fine-tuning will inherit.

### 13.6 Cost optimization

Reusing an existing pretrained base model instead of attempting pretraining is itself the single biggest cost optimization available.

---

## 14. Summary

### 14.1 Key takeaways

- Pretraining builds broad general knowledge from a massive dataset.
- Fine-tuning specializes an already pretrained base model using a much smaller dataset.
- Fine-tuning is fundamentally limited by what the base model learned during pretraining.

### 14.2 Important points to remember

- Almost no team needs to pretrain their own base model from scratch.
- Choose a base model whose pretraining already suits the target task well.
- The next lesson covers fine-tuning versus prompt engineering comparing two ways to adapt a model.

### 14.3 Quick revision

Pretraining builds broad general knowledge from massive data and fine-tuning specializes that already pretrained model using a much smaller targeted dataset. The next lesson covers fine-tuning versus prompt engineering comparing two ways to adapt a model.

