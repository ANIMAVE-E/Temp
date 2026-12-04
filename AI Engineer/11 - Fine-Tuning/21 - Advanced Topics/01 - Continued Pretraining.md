# Continued Pretraining

*AI Engineer › Fine-Tuning › Advanced Topics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/continued-pretraining

The previous module covered production fine-tuning practices like MLflow and retraining pipelines. This module turns to advanced fine-tuning topics starting with continued pretraining training an already-pretrained model further on more raw text before any task-specific fine-tuning happens.

![An already pretrained base model continuing pretraining on more raw text data gaining broader or deeper knowledge before fine-tuning](../images/continued-pretraining/1785874806273-274423530.png)

*This is exactly what continued pretraining does: it trains an already-pretrained model further on more raw text expanding its knowledge before any task-specific fine-tuning begins.*

---

## 1. Introduction

### 1.1 What is it?

Continued pretraining (often shortened to CPT) takes a model that has already finished pretraining and trains it further with the same next token prediction objective on more raw unlabeled text. The new text is usually from a domain or a language or a time period the original data covered poorly.

### 1.2 Why does it exist?

Continued pretraining exists because a base model's original training data may be outdated or lack coverage of a specific domain and further pretraining can fill those gaps before fine-tuning.

### 1.3 Why should you learn it?

Continued pretraining is a foundational technique underlying the more specific domain and task-adaptive pretraining approaches covered in the next two lessons.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A professional who reads broadly in their field to stay current before specializing in a specific project builds a deeper general foundation first. Continued pretraining gives a model this same kind of broader foundation before task-specific work.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team building a GST helpdesk assistant finds that an open base model knows general English well but confuses GSTR-1 with GSTR-3B and does not know how input tax credit rules work. Writing thousands of question and answer pairs would not fix this because the model lacks the underlying knowledge. Continued pretraining on circulars and notifications and filing guides gives the model that knowledge first. Instruction tuning then teaches it how to answer.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Pretraining versus fine-tuning covered in an earlier module distinguished these two stages. Continued pretraining shows that the pretraining stage itself can be revisited and extended before fine-tuning begins.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Continued pretraining | Training an already-pretrained model further on additional raw text |
| Raw text corpus | Unlabeled text used for pretraining without specific instruction or task structure |
| Knowledge gap | Information missing from a model's original pretraining data |

### 3.2 Fundamental principles

Supervised fine-tuning trains on labeled instruction examples and mainly teaches format and behaviour. Continued pretraining trains on raw unlabeled text with the causal language modeling loss. It mainly adds knowledge and vocabulary. The loss is computed on every token of the text and not only on an answer part.

![Supervised fine-tuning training on labeled instruction examples compared with continued pretraining training further on raw unlabeled text](../images/continued-pretraining/1785874810161-706819191.png)

*This comparison is exactly why continued pretraining happens before not instead of the fine-tuning techniques covered throughout most of this course.*

### 3.3 Important components

- The raw text corpus covered in this lesson as the unlabeled data used for this stage.
- Causal language modeling loss covered in an earlier module as the training mechanism this stage relies on.
- The knowledge gap covered here as what continued pretraining is designed to fill.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Start with a base model that already finished initial pretraining.
> - Continue training on an additional raw text corpus.
> - The model absorbs new knowledge using causal language modeling loss.
> - The enhanced base model becomes ready for further fine-tuning.

### 4.2 Internal processing

Internally nothing new happens in the model. The tokenizer turns the new text into tokens. The model predicts each next token and the cross entropy loss is backpropagated exactly as in original pretraining. What changes is the data mix and the optimizer schedule. The learning rate is warmed up again from a small value and then decayed. A share of general text is usually replayed so the model does not forget what it already knew.

![A base model continuing training on additional raw text absorbing new knowledge using causal language modeling loss ready for further fine-tuning](../images/continued-pretraining/1785874812294-995743996.png)

*This flow is exactly how continued pretraining extends a model's foundational knowledge before any task-specific work begins.*

### 4.3 Data flow

Continued pretraining helps most when the gap is knowledge and not behaviour. Typical cases are a new language such as Hindi or Tamil. Others are a specialised field such as law or medicine or tax. A programming language the base model saw little of is another case and so is text from after the original data cutoff.

![Continued pretraining helping most when adding knowledge from a new time period or domain and improving general capability before task-specific tuning](../images/continued-pretraining/1785874814103-936827975.png)

*This is exactly the kind of situation where extending pretraining pays off before moving on to more targeted fine-tuning.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An existing pretrained model undergoes continued pretraining on an additional raw text corpus producing an enhanced base model with broader or more current knowledge used as the starting point for instruction or task-specific fine-tuning.

![An existing pretrained model undergoing continued pretraining on additional raw text enhanced base model produced used as starting point for fine-tuning](../images/continued-pretraining/1785874816484-905515547.png)

*This end-to-end view is exactly how continued pretraining fits as an optional but valuable stage before the fine-tuning techniques covered throughout this course.*

### 5.2 Component interaction

- The next lesson covers domain-adaptive pretraining continuing pretraining on a specific domain's text.
- This connects directly to pretraining versus fine-tuning covered in an earlier module as the broader concept this technique extends.
- It also connects to what-is-sft covered in an earlier module since continued pretraining typically happens before supervised fine-tuning.

### 5.3 Scalability considerations

Continued pretraining is measured in tokens and not examples. Domain runs usually range from a few hundred million to hundreds of billions of tokens. Meta's Code Llama for example continued Llama 2 on about 500 billion tokens of code. Even a small run on a 7B model needs multi GPU training with DeepSpeed or FSDP. So check whether retrieval or fine-tuning alone can close the gap before paying for it.

### 5.4 Where it fits in production

Production teams use continued pretraining when a base model's knowledge is genuinely outdated or missing coverage of an important domain.

---

## 6. Examples

### 6.1 Beginner example

Train a small model on general sentences and then continue it on GST sentences only. Its perplexity on GST text drops sharply while its perplexity on the general text shoots up. This is catastrophic forgetting and the code in section 7 shows it.

### 6.2 Intermediate example

Continue a 0.5B to 1.5B open base model with the Hugging Face Trainer on a few hundred megabytes of domain text mixed with 20 percent general text. Use a cosine schedule with a short warmup. Compare perplexity on a held out domain set and a held out general set before and after.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Sarvam AI's OpenHathi model was built by extending the Llama 2 7B tokenizer with Hindi tokens and continuing pretraining on Hindi text so the model could read and write Hindi far better than the original. Alibaba's Qwen2.5-Coder and DeepSeek-Coder-V2 were likewise built by continuing general base models on trillions of tokens of code before instruction tuning.

---

## 7. Code Implementation

### 7.1 Complete implementation

The first program is a tiny but real continued pretraining run that works offline. It uses a small GPT-2 model with a character vocabulary. The model is first trained on general sentences and then continued on GST sentences in two ways. One run uses GST text only and the other uses GST text plus replayed general text. Perplexity shows both the gain and the forgetting.

```python
import math
import random
import torch
from transformers import GPT2Config, GPT2LMHeadModel

general = [
    "the train to delhi leaves at six in the morning.",
    "she bought fresh vegetables from the market today.",
    "the cricket match was stopped because of rain.",
    "my brother is learning to cook dal and rice.",
    "the school bus picks up children near the temple.",
    "we watched a movie and then had chai at home.",
]
domain = [
    "gst is charged on the supply of goods and services.",
    "input tax credit can be claimed on eligible purchases.",
    "the gstr-3b return is filed every month by the taxpayer.",
    "igst applies to inter state supply of goods.",
    "cgst and sgst apply to intra state supply.",
    "late filing of a return attracts interest and a fee.",
]
chars = sorted(set("".join(general + domain)))
stoi = {c: i for i, c in enumerate(chars)}

def encode(text):
    return torch.tensor([stoi[c] for c in text])

def batch_loss(model, texts):
    ids = torch.nn.utils.rnn.pad_sequence([encode(t) for t in texts], batch_first=True, padding_value=-100)
    inputs = ids.clamp(min=0)
    return model(input_ids=inputs, labels=ids).loss

def perplexity(model, texts):
    model.eval()
    with torch.no_grad():
        loss = batch_loss(model, texts)
    model.train()
    return math.exp(loss.item())

def train(model, texts, steps, lr):
    opt = torch.optim.AdamW(model.parameters(), lr=lr)
    for _ in range(steps):
        batch = random.sample(texts, 4)
        loss = batch_loss(model, batch)
        loss.backward()
        opt.step()
        opt.zero_grad()

def report(name, model):
    print(f"{name:<28} general ppl {perplexity(model, general):6.2f}   gst ppl {perplexity(model, domain):6.2f}")

torch.manual_seed(0)
random.seed(0)
config = GPT2Config(vocab_size=len(chars), n_positions=64, n_embd=64, n_layer=2, n_head=4, bos_token_id=0, eos_token_id=0)
base = GPT2LMHeadModel(config)
train(base, general, steps=300, lr=3e-3)
report("base model", base)
state = {k: v.clone() for k, v in base.state_dict().items()}

random.seed(1)
domain_only = GPT2LMHeadModel(config)
domain_only.load_state_dict(state)
train(domain_only, domain, steps=300, lr=3e-3)
report("continued, gst text only", domain_only)

random.seed(1)
with_replay = GPT2LMHeadModel(config)
with_replay.load_state_dict(state)
train(with_replay, domain + general, steps=300, lr=3e-3)
report("continued, gst + replay", with_replay)

```

```text
base model                   general ppl   1.02   gst ppl 1212.24
continued, gst text only     general ppl 208.91   gst ppl   1.01
continued, gst + replay      general ppl   1.02   gst ppl   1.02
```

### 7.2 Code explanation

- The base model is a 2 layer GPT2LMHeadModel built from a config so nothing is downloaded. Characters are the tokens to keep it small.
- batch_loss pads the batch with -100 so padded positions are ignored by the causal language modeling loss. This is the same loss used in original pretraining.
- Both continued models start from the same saved base weights so the comparison is fair.
- With GST text only the GST perplexity falls from about 1212 to 1.01 but general perplexity rises from 1.02 to about 209: the model forgot its general text.
- With general text replayed in the mix the model learns GST text and keeps its general text. Replay is the simplest defence against forgetting.
- The numbers come from memorised training sentences on a tiny model. Real runs measure perplexity on held out text but the pattern is the same.

### 7.3 On a real model

The second program shows how the same idea looks on a real open base model with the Hugging Face Trainer. It needs a GPU and downloads the model so it is shown for reference. The domain files are mixed with 20 percent general replay text using interleave_datasets. DataCollatorForLanguageModeling with mlm=False builds causal language modeling labels. The learning rate is warmed up again and decayed with a cosine schedule.

```python
from datasets import load_dataset, interleave_datasets
from transformers import (
    AutoModelForCausalLM,
    AutoTokenizer,
    DataCollatorForLanguageModeling,
    Trainer,
    TrainingArguments,
)

base_model = "Qwen/Qwen2.5-0.5B"
tokenizer = AutoTokenizer.from_pretrained(base_model)
model = AutoModelForCausalLM.from_pretrained(base_model, dtype="auto")

domain = load_dataset("text", data_files={"train": "gst_corpus/*.txt"}, split="train")
general = load_dataset("text", data_files={"train": "general_replay/*.txt"}, split="train")
mixed = interleave_datasets([domain, general], probabilities=[0.8, 0.2], seed=42)

def tokenize(batch):
    return tokenizer(batch["text"], truncation=True, max_length=1024)

tokenized = mixed.map(tokenize, batched=True, remove_columns=["text"])
collator = DataCollatorForLanguageModeling(tokenizer=tokenizer, mlm=False)

args = TrainingArguments(
    output_dir="cpt-gst",
    learning_rate=2e-5,
    lr_scheduler_type="cosine",
    warmup_steps=0.03,
    per_device_train_batch_size=4,
    gradient_accumulation_steps=8,
    max_steps=2000,
    bf16=True,
    logging_steps=50,
    save_steps=500,
)

trainer = Trainer(
    model=model,
    args=args,
    train_dataset=tokenized,
    data_collator=collator,
    processing_class=tokenizer,
)
trainer.train()
trainer.save_model("cpt-gst/final")

```

### 7.4 Best coding practices

- Warm the learning rate up again and decay it. A peak learning rate around the end of the original schedule or a little lower is a common starting point. Too high causes forgetting and too low adds little knowledge.
- Mix in replay data from the original kind of text (often 5 to 25 percent) to limit catastrophic forgetting.
- Use the base model and not the chat model as the starting point and run instruction tuning afterwards.
- Keep a held out general set and a held out domain set and evaluate both at every checkpoint.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers and Datasets for the model and the causal language modeling collator and for streaming large text corpora.
- DeepSpeed or PyTorch FSDP with Accelerate for sharding a multi billion parameter model across GPUs.
- Megatron-LM and NVIDIA NeMo for very large runs. Unsloth works for low memory single GPU continued pretraining with LoRA.

### 8.2 Frameworks

LLaMA-Factory and Axolotl support a pretraining stage that takes raw text files. So the same config style used for SFT can be reused for continued pretraining.

### 8.3 Tools

Perplexity covered in an earlier module helps measure how much continued pretraining actually improved the model's grasp of new text.

### 8.4 When to use each

Use retrieval when the knowledge changes often or must be cited. Use SFT when the model knows enough but answers in the wrong format. Use continued pretraining when the model lacks the language or vocabulary or background of a field and you have a large amount of raw text for it.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Continued pretraining fills genuine knowledge gaps in a base model before fine-tuning.
- It can improve overall model quality across many downstream tasks at once.

### 9.2 Drawbacks

- It requires significant compute similar to original pretraining at a smaller scale.
- Poorly managed continued pretraining risks catastrophic forgetting of existing capabilities.

### 9.3 Trade-offs

Continued pretraining trades additional compute cost for a stronger more current foundation before task-specific fine-tuning.

### 9.4 Common mistakes

- Using too high a learning rate risking catastrophic forgetting of valuable existing knowledge.
- Skipping continued pretraining when a base model genuinely lacks important domain coverage.

---

## 10. Best Practices

### 10.1 Industry standards

Published recipes such as Simple and Scalable Strategies to Continually Pre-train Large Language Models (Ibrahim and others 2024) show that re-warming and re-decaying the learning rate together with a small replay share can match the quality of retraining from scratch on the combined data at a fraction of the cost.

### 10.2 Optimization techniques

Monitor perplexity on both new and original evaluation data to confirm continued pretraining is helping without causing forgetting.

### 10.3 Performance recommendations

Validate the resulting model's general capabilities not just its performance on the new data before proceeding to fine-tuning.

---

## 11. Real Company Usage

### 11.1 Meta

Meta built Code Llama by continuing Llama 2 on about 500 billion tokens of code. It built Llama 2 Long by continuing Llama 2 on longer sequences.

### 11.2 Alibaba Qwen

Qwen2.5-Coder was built by continuing the Qwen2.5 base models on about 5.5 trillion tokens of code and code related text.

### 11.3 DeepSeek

DeepSeek-Coder-V2 was continued from an intermediate DeepSeek-V2 checkpoint on 6 trillion additional tokens focused on code and maths.

### 11.4 Sarvam AI

Sarvam AI's OpenHathi extended the Llama 2 tokenizer with Hindi tokens and continued pretraining so the model handles Hindi and Hinglish.

### 11.5 Amazon

Amazon Bedrock offers continued pre-training as a model customization job that takes unlabeled text from S3.

### 11.6 Microsoft

Microsoft Research's AdaptLLM work continued pretraining on biomedicine and finance and law text converted into reading comprehension style tasks.

### 11.7 Production architecture

A typical production pipeline includes continued pretraining as an optional stage before instruction tuning used when the base model needs broader or more current knowledge.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Extend the offline GPT-2 example into a small experiment that measures how much replay is needed to stop forgetting.

### 12.2 Step-by-step implementation

1. Split both the general and the GST sentences into train and held out sets.
2. Continue the base model with replay shares of 0 then 10 then 25 and then 50 percent.
3. Record held out perplexity on both sets for each run.
4. Plot domain gain against general loss and pick the smallest replay share that keeps general perplexity close to the base model.

### 12.3 Production-ready approach

A production-ready approach uses a lower learning rate than original pretraining monitors for catastrophic forgetting and validates general capability before proceeding to fine-tuning.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is starting continued pretraining from the chat or instruct version of a model. The raw text training erodes the chat behaviour. So start from the base model and redo instruction tuning afterwards. Another is forgetting to add new tokens to the tokenizer and resize the embeddings when a new script such as Devanagari splits into many byte level pieces.

### 13.2 Debugging techniques

When a model's general performance degrades after continued pretraining check whether the learning rate was too high or the new data too narrow.

### 13.3 Monitoring

Monitor perplexity on both the new data and a held-out general evaluation set throughout continued pretraining.

### 13.4 Logging

Log the additional text corpus source and training configuration used for every continued pretraining run.

### 13.5 Security

Review the additional text corpus for sensitive or inappropriate content before including it in continued pretraining.

### 13.6 Cost optimization

Focus continued pretraining specifically on the genuine knowledge gap identified avoiding unnecessarily broad expensive training.

---

## 14. Summary

### 14.1 Key takeaways

- Continued pretraining trains an already-pretrained model further on additional raw text.
- It fills genuine knowledge gaps before task-specific fine-tuning begins.
- It requires careful learning rate management to avoid catastrophic forgetting.

### 14.2 Important points to remember

- Use a lower learning rate than original pretraining.
- Monitor for catastrophic forgetting throughout the process.
- The next lesson covers domain-adaptive pretraining continuing pretraining on a specific domain's text.

### 14.3 Quick revision

Continued pretraining trains an already-pretrained model further on additional raw text filling genuine knowledge gaps before task-specific fine-tuning begins. The next lesson covers domain-adaptive pretraining continuing pretraining on a specific domain's text.

