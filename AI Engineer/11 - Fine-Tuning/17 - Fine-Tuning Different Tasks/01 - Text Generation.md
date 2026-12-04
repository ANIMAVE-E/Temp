# Text Generation

*AI Engineer › Fine-Tuning › Fine-Tuning Different Tasks* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/text-generation

The previous module covered fine-tuning frameworks like Transformers and PEFT. This module turns to fine-tuning for specific tasks starting with text generation adapting a base model to produce text matching a particular style tone or domain.

![A base language model fine-tuned on domain-specific generated text producing text matching a desired style and content](../images/text-generation/1785871761666-75751687.png)

*This is exactly what text generation fine-tuning does: it adapts a base model on domain-specific examples so it produces text matching a desired style and content.*

---

## 1. Introduction

### 1.1 What is it?

Text generation fine-tuning adapts a base language model to produce text matching a specific style tone or domain using examples of the desired output.

### 1.2 Why does it exist?

Text generation fine-tuning exists because a general pretrained model often does not naturally produce text matching a specific brand voice creative style or specialized domain without further adaptation.

### 1.3 Why should you learn it?

Text generation is the most common fine-tuning job in practice. Brand copy and product descriptions and support replies in a house style all fall under it. It is also the base pattern for the rest of this module. Instruction following and chat models and summarization all reuse the same prompt and completion training loop that you will build here.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A new writer studying a publication's past articles learns to match its specific tone and style before contributing their own pieces. Fine-tuning for text generation teaches a model this same kind of stylistic adaptation.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wanting a model that consistently writes in their brand's specific voice rather than a generic tone needs text generation fine-tuning to adapt a base model to that style.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Causal language modeling loss covered in an earlier module is the mechanism. Text generation fine-tuning applies that same mechanism specifically toward matching a target style or domain.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Style adaptation | Fine-tuning a model to match a specific tone voice or writing pattern |
| Domain-specific text | Text drawn from a particular field or context the model should specialize in |
| Prompt and completion pair | One training example. The prompt is the input and the completion is the text in the target style |
| Label masking | Setting the labels of prompt tokens to -100 so the loss is computed only on the completion |
| Continued pretraining | Training on raw domain text with no prompts at all. Useful for vocabulary but weaker for a specific output format |

### 3.2 Fundamental principles

A general pretrained model has broad generic text generation ability. A model fine-tuned for text generation instead focuses on a specific style or domain. The training signal is the same next token prediction you met with causal language modeling loss. What changes is the data. Every example shows the model a prompt and the exact kind of text you want back. With label masking the model is graded only on the completion so it learns how to answer and not how to repeat prompts.

![A general pretrained model with broad generic text generation ability compared with a model fine-tuned for a specific style or domain](../images/text-generation/1785871763597-918377154.png)

*This comparison is exactly why text generation fine-tuning matters for applications needing a distinctive consistent voice.*

### 3.3 Important components

- Generation examples as the training data demonstrating the target style. For a brand voice a few hundred to a few thousand clean examples are typical.
- Causal language modeling loss covered in an earlier module as the underlying training mechanism.
- A parameter efficient method such as LoRA so you train well under one percent of the weights.
- Decoding settings at inference time such as temperature and top_p and repetition_penalty which shape the final text as much as training does.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Collect examples of the desired generation style.
> - Fine-tune using causal language modeling loss.
> - The model learns to produce text matching that style.
> - Generated output reflects the target domain or tone.

### 4.2 Internal processing

Each prompt and completion pair is tokenized and joined into one sequence. The labels are a copy of the token ids with every prompt position replaced by -100. PyTorch's cross entropy ignores -100 so only completion tokens add to the loss. During each step the model predicts every next token. The loss measures how far those predictions are from the target style text. Gradients then update only the small LoRA matrices while the base weights stay frozen.

As training goes on the loss on the training set falls. The loss on a held out set should fall too. When training loss keeps dropping but held out loss rises the model has started to memorise exact phrases. That is the moment to stop.

![Examples of desired style collected fine-tuning using causal language modeling loss model learning to match style output reflecting target domain](../images/text-generation/1785871766277-569792320.png)

*This flow is exactly how text generation fine-tuning shapes a general model into one producing consistent on-target output.*

### 4.3 Data flow

Data flows from raw content such as old campaigns or approved replies into a cleaning step that removes empty and duplicate rows. Clean rows become prompt and completion pairs in a JSONL file. The trainer turns them into token ids and masked labels. The output is a small adapter file of a few megabytes that you load on top of the base model at serving time. Common uses include marketing copy in a brand voice and product descriptions and creative writing in a fixed style.

![Common text generation use cases including marketing copy in a brand's voice and creative writing in a specific style](../images/text-generation/1785871768762-96839235.png)

*This is exactly the kind of practical application text generation fine-tuning is used for in real projects.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A base model plus domain-specific text examples gets fine-tuned using causal language modeling loss adapting the model to generate text in the target style deployed for consistent on-brand text generation.

![A base model plus domain-specific examples fine-tuned using causal language modeling loss adapted to target style deployed for consistent generation](../images/text-generation/1785871771312-180266577.png)

*This end-to-end view is exactly how text generation fine-tuning fits into producing a model ready for a specific content application.*

### 5.2 Component interaction

- The next lesson covers instruction following which trains a model to obey many kinds of instructions rather than one style.
- This connects directly to causal language modeling loss covered in an earlier module as the underlying training mechanism.
- It also connects to the previous module on fine-tuning frameworks. TRL and PEFT from that module do the heavy lifting in the code below.

### 5.3 Scalability considerations

Text generation fine-tuning scales with the amount and quality of style-matching examples available more diverse examples generally producing more robust style adaptation.

### 5.4 Where it fits in production

Production content and marketing systems commonly rely on text generation fine-tuning to maintain a consistent brand voice at scale.

---

## 6. Examples

### 6.1 Beginner example

Start by turning raw content into clean prompt and completion pairs. Empty rows and exact duplicates are removed because duplicates make the model repeat those lines more often.

```python
import json
from collections import Counter

raw_rows = [
    {"product": "masala chai", "copy": "Garam chai, thanda dimaag. Sip slow, think sharp."},
    {"product": "filter coffee", "copy": "Strong like Chennai mornings. Smooth like Sunday."},
    {"product": "lassi", "copy": "Thick, cold and full of Punjab. One glass is never enough."},
    {"product": "lassi", "copy": "Thick, cold and full of Punjab. One glass is never enough."},
    {"product": "nimbu pani", "copy": ""},
]


def to_example(row: dict) -> dict:
    return {
        "prompt": f"Write a tagline for our {row['product']}:",
        "completion": " " + row["copy"].strip(),
    }


seen = set()
examples = []
for row in raw_rows:
    if not row["copy"].strip():
        continue
    key = (row["product"], row["copy"])
    if key in seen:
        continue
    seen.add(key)
    examples.append(to_example(row))

with open("brand_voice.jsonl", "w", encoding="utf-8") as f:
    for ex in examples:
        f.write(json.dumps(ex, ensure_ascii=False) + "\n")

print(f"kept {len(examples)} of {len(raw_rows)} rows")
print(examples[0])
words = Counter(w.strip(".,").lower() for ex in examples for w in ex["completion"].split())
print("most common words:", words.most_common(3))

```

Running it prints:

```text
kept 3 of 5 rows
{'prompt': 'Write a tagline for our masala chai:', 'completion': ' Garam chai, thanda dimaag. Sip slow, think sharp.'}
most common words: [('like', 2), ('garam', 1), ('chai', 1)]
```

### 6.2 Intermediate example

With a JSONL file ready the usual high level route is TRL's SFTTrainer. A dataset with prompt and completion columns is recognised automatically and the loss is computed only on the completion part by default. The code below ran on a laptop CPU in under ten seconds with TRL 1.x and saves a LoRA adapter.

```python
from datasets import Dataset
from peft import LoraConfig
from trl import SFTConfig, SFTTrainer

train_dataset = Dataset.from_list([
    {"prompt": "Write a tagline for our masala chai:", "completion": " Garam chai, thanda dimaag. Sip slow, think sharp."},
    {"prompt": "Write a tagline for our filter coffee:", "completion": " Strong like Chennai mornings. Smooth like Sunday."},
    {"prompt": "Write a tagline for our lassi:", "completion": " Thick, cold and full of Punjab. One glass is never enough."},
    {"prompt": "Write a tagline for our nimbu pani:", "completion": " Khatta, meetha, namkeen. Summer sorted in one sip."},
])

trainer = SFTTrainer(
    model="gpt2",
    train_dataset=train_dataset,
    args=SFTConfig(
        output_dir="brand-voice-lora",
        num_train_epochs=15,
        per_device_train_batch_size=1,
        learning_rate=2e-3,
        logging_steps=10,
        report_to="none",
    ),
    peft_config=LoraConfig(r=8, lora_alpha=16, target_modules=["c_attn"], task_type="CAUSAL_LM"),
)
trainer.train()
trainer.save_model("brand-voice-lora")

```

The logged loss on this tiny dataset fell from about 5.6 to about 1.2 over 15 epochs. Real projects use far more data and usually 1 to 3 epochs.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A production marketing team fine-tunes a model on their brand's past content letting it generate new copy that consistently matches their established voice.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is the same idea written by hand so you can see every moving part. It applies LoRA to GPT-2 and masks the prompt tokens and trains on four brand style taglines. It needs only transformers and peft and torch and the small gpt2 checkpoint.

```python
import torch
from peft import LoraConfig, get_peft_model
from transformers import AutoModelForCausalLM, AutoTokenizer

torch.manual_seed(0)

examples = [
    ("Write a tagline for our masala chai:", " Garam chai, thanda dimaag. Sip slow, think sharp."),
    ("Write a tagline for our filter coffee:", " Strong like Chennai mornings. Smooth like Sunday."),
    ("Write a tagline for our lassi:", " Thick, cold and full of Punjab. One glass is never enough."),
    ("Write a tagline for our nimbu pani:", " Khatta, meetha, namkeen. Summer sorted in one sip."),
]

tokenizer = AutoTokenizer.from_pretrained("gpt2")
tokenizer.pad_token = tokenizer.eos_token
model = AutoModelForCausalLM.from_pretrained("gpt2")

config = LoraConfig(r=8, lora_alpha=16, target_modules=["c_attn"], lora_dropout=0.0, fan_in_fan_out=True, task_type="CAUSAL_LM")
model = get_peft_model(model, config)
model.print_trainable_parameters()


def encode(prompt: str, completion: str) -> dict:
    prompt_ids = tokenizer(prompt)["input_ids"]
    completion_ids = tokenizer(completion + tokenizer.eos_token)["input_ids"]
    input_ids = prompt_ids + completion_ids
    labels = [-100] * len(prompt_ids) + completion_ids
    return {"input_ids": torch.tensor([input_ids]), "labels": torch.tensor([labels])}


batches = [encode(p, c) for p, c in examples]
optimizer = torch.optim.AdamW(model.parameters(), lr=2e-3)

model.train()
for epoch in range(15):
    total = 0.0
    for batch in batches:
        loss = model(**batch).loss
        loss.backward()
        optimizer.step()
        optimizer.zero_grad()
        total += loss.item()
    if epoch in (0, 14):
        print(f"epoch {epoch + 1}: mean loss {total / len(batches):.2f}")

model.eval()
prompt = "Write a tagline for our masala chai:"
inputs = tokenizer(prompt, return_tensors="pt")
with torch.no_grad():
    out = model.generate(**inputs, max_new_tokens=20, do_sample=False, pad_token_id=tokenizer.eos_token_id)
print(tokenizer.decode(out[0][inputs["input_ids"].shape[1]:], skip_special_tokens=True).strip())

```

### 7.2 Code explanation

Running it prints:

```text
trainable params: 294,912 || all params: 124,734,720 || trainable%: 0.2364
epoch 1: mean loss 6.12
epoch 15: mean loss 0.59
Garam chai, thanda dimaagam chandaagam. Sip slow,
```

- LoraConfig targets c_attn which is GPT-2's combined query key value projection. Only 294912 of 124.7 million weights are trainable.
- encode joins prompt and completion token ids and sets the prompt labels to -100 so only the tagline is scored.
- The loop runs 15 passes over four examples. The mean loss falls from 6.12 to 0.59 which shows the model is fitting the style.
- The generated tagline starts with the trained words and then drifts into nonsense. Four examples are enough to copy a phrase but not to learn a voice. This is the overfitting problem from section 9 in miniature.

### 7.3 Best coding practices

- Use diverse high quality examples that genuinely represent the target style consistently.
- Mask the prompt tokens or use a trainer that does it for you so the model is not trained to repeat prompts.
- Keep a held out set of examples and compare its loss with the training loss after every epoch.
- Combine with LoRA covered in an earlier module for efficient text generation fine-tuning.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers and PEFT covered in an earlier module providing the core model and LoRA support.
- TRL whose SFTTrainer handles prompt and completion datasets and label masking and LoRA in a few lines.
- Axolotl and LLaMA-Factory and Unsloth covered in an earlier module which wrap the same steps in a config file.

### 8.2 Frameworks

Most fine-tuning frameworks covered in this course support text generation fine-tuning as a standard use case.

### 8.3 Tools

Human review tools help evaluate whether generated text genuinely matches the target style consistently.

### 8.4 When to use each

Try prompting with a few examples first. If a long few shot prompt already gives the right style there is no need to fine-tune. Fine-tune when the style must hold across thousands of requests or when the few shot prompt becomes too long and costly. Use continued pretraining on raw text only when the model lacks the domain vocabulary itself.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Text generation fine-tuning produces consistent on-brand or on-domain output at scale.
- It builds directly on the standard causal language modeling loss covered earlier in this course.

### 9.2 Drawbacks

- Overly narrow training examples can make the model too repetitive or rigid in its output.
- Style adaptation quality depends heavily on the diversity and consistency of training examples.

### 9.3 Trade-offs

Text generation fine-tuning trades some generality for a more consistent targeted style matching a specific need.

### 9.4 Common mistakes

- Using too few or too repetitive training examples causing the model to overfit to specific phrases.
- Training on the prompt tokens too so the model learns to echo prompts.
- Running many epochs on a small dataset. The training loss looks great while real output gets worse.
- Not validating generated output with human review before deployment.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice uses a diverse representative set of style examples combined with LoRA for efficient text generation fine-tuning.

### 10.2 Optimization techniques

Balance training example diversity with consistency ensuring the model learns genuine style patterns rather than memorizing exact phrases.

### 10.3 Performance recommendations

Combine automated evaluation with human review. Track held out loss during training. Then generate answers for a fixed set of fresh prompts and have reviewers compare the base model and the tuned model side by side without knowing which is which.

---

## 11. Real Company Usage

### 11.1 Google

Google Cloud's Vertex AI offers supervised tuning of Gemini models from prompt and response examples.

### 11.2 OpenAI

OpenAI offers supervised fine-tuning of several of its models through its fine-tuning API using chat formatted JSONL examples.

### 11.3 Meta

Meta releases Llama models with open weights so teams can fine-tune them on their own text with tools such as TRL and PEFT.

### 11.4 Hugging Face

Hugging Face maintains TRL and PEFT and hosts many community LoRA adapters trained for particular styles and domains.

### 11.5 Amazon

Amazon Bedrock supports fine-tuning of selected foundation models into custom models for a customer's own content.

### 11.6 Microsoft

Microsoft's Azure AI platform offers fine-tuning of hosted models including Azure OpenAI models.

### 11.7 Production architecture

A typical production content pipeline cleans approved past content into prompt and completion pairs. It trains a LoRA adapter and evaluates it on held out prompts. It serves the adapter on top of the base model with tuned decoding settings.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small brand voice generator. Prepare a JSONL dataset of at least 50 taglines and train a LoRA adapter on a small model. Compare its output with the base model.

### 12.2 Step-by-step implementation

1. Collect and clean examples and save them as prompt and completion pairs.
2. Hold back ten percent of the examples as a validation set.
3. Train a LoRA adapter with SFTTrainer and log training and validation loss.
4. Generate taglines for five new products with the base model and the tuned model and compare them.
5. Consider how this would scale to a real text generation fine-tuning project.

### 12.3 Production-ready approach

A production-ready approach collects diverse representative style examples combines fine-tuning with LoRA for efficiency and validates output with human review.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a model that overfits to specific training phrases producing repetitive or unnatural generated text.

### 13.2 Debugging techniques

When generated text seems overly repetitive review training data diversity and remove duplicates. Reduce the number of epochs or the learning rate. At inference time try a mild repetition_penalty and sampling with temperature around 0.7 before retraining.

### 13.3 Monitoring

Monitor generated output quality and style consistency over time especially as the model is used for new unseen prompts.

### 13.4 Logging

Log the training data source and fine-tuning configuration used for every text generation model.

### 13.5 Security

Review training text for sensitive or proprietary content before including it in a fine-tuning dataset.

### 13.6 Cost optimization

Combining text generation fine-tuning with LoRA keeps training costs low while still achieving strong style adaptation.

---

## 14. Summary

### 14.1 Key takeaways

- Text generation fine-tuning adapts a model to produce text in a specific style tone or domain.
- It builds on the standard causal language modeling loss covered earlier in this course.
- It is widely used for marketing creative and brand-consistent content applications.

### 14.2 Important points to remember

- Use diverse representative training examples to avoid overfitting.
- Validate generated output with human review before deployment.
- The next lesson covers instruction following fine-tuning a model to reliably follow given instructions.

### 14.3 Quick revision

Text generation fine-tuning adapts a base model to produce text matching a specific style tone or domain using diverse examples of the target output. The next lesson covers instruction following fine-tuning a model to reliably follow given instructions.

