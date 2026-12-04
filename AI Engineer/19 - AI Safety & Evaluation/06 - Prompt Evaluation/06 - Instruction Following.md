# Instruction Following

*AI Engineer › AI Safety & Evaluation › Prompt Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/instruction-following

The previous module covered the fine-tuning frameworks themselves: Transformers and PEFT and TRL and tools built on them such as Unsloth and LLaMA-Factory. This module uses those tools on specific tasks. We start with the most important one. Instruction following means fine-tuning a model so that it treats the text it receives as a request to carry out and not as a document to continue.

![A base model trained on raw text fine-tuned on instruction and response pairs learning to reliably follow given instructions](../images/instruction-following/1785871910555-693877212.png)

*This is exactly what instruction following fine-tuning does: it trains a model on instruction and response pairs so it reliably understands and executes what it is asked to do.*

---

## 1. Introduction

### 1.1 What is it?

Instruction following fine-tuning (also called instruction tuning) is supervised fine-tuning on pairs of an instruction and the correct response. Each pair is formatted with a fixed prompt template. The model is trained with the usual next token loss but only on the response tokens. After enough diverse pairs the model learns the general habit of reading a request and answering it. It can then handle instructions it never saw during training.

### 1.2 Why does it exist?

A pretrained base model has only learned to predict the next token of web text. If you give it "Write three tips for a job interview" it may continue with more questions from the same imaginary forum page or a list of article titles. Nothing in pretraining tells it that this text is a command. Instruction tuning adds that missing signal. The FLAN paper from Google (2021) showed that fine-tuning on many tasks written as instructions improved zero-shot results on unseen tasks. OpenAI's InstructGPT paper (2022) used the same supervised step as the first stage before reinforcement learning from human feedback.

### 1.3 Why should you learn it?

Almost every chat model you call through an API went through this stage. If you fine-tune an open model for your own product you will either start from an instruct checkpoint or run instruction tuning yourself. Knowing how the data is formatted and which tokens the loss is computed on is what separates a fine-tune that works from one that rambles or never stops.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a new support executive at a Bengaluru fintech. On day one they know English and they know banking. But when a customer writes "Block my card" they may reply with a long explanation of how cards work. Their senior shows them fifty real tickets and the ideal reply to each. After that they act on requests directly. Instruction tuning is the same training step for a model. It already knows language from pretraining. The examples teach it to act on what is asked.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team builds an internal assistant on an open base model. Users type "Give me last quarter's top three risks in bullet points". The base model writes a paragraph about risk management in general. It ignores the bullet points and keeps generating until it hits the token limit. Instruction tuning on a few thousand good examples fixes all three problems: the model answers the actual question and respects the format and stops at the end of its answer.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The instruction dataset and prompt-completion format lessons in Module 4 described how this kind of data is stored. The what-is-sft lesson in Module 5 described the training method. This lesson connects them. It shows what behaviour the training produces and which details decide whether the model generalises to new requests or only memorises the training set.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Instruction | The request given to the model such as "Summarise this email in two lines" |
| Input or context | Optional extra text the instruction refers to such as the email itself |
| Response | The correct output the model should produce for that instruction |
| Prompt template | The fixed layout that wraps instruction and response such as the Alpaca "### Instruction:" style or a chat template |
| Completion-only loss | Computing the loss only on response tokens by setting prompt labels to -100 |
| EOS token | The end of sequence token appended to every response so the model learns when to stop |
| Instruction tuning | Supervised fine-tuning on many such pairs to give a model general request-following behaviour |

### 3.2 Fundamental principles

A base model continues text. An instruction-tuned model answers it. The model weights are the same kind of network in both cases. Only the training data differs. Two principles matter most. First the diversity of tasks matters more than the raw count of examples. Meta's LIMA paper (2023) reported strong results from only about 1,000 carefully chosen examples. Second the format at training time must match the format at inference time. A model tuned on one template and served with another often behaves like a base model again.

![A base model simply continuing text naturally compared with an instruction-tuned model understanding and executing given instructions](../images/instruction-following/1785871912494-294733882.png)

*This comparison is exactly the transformation instruction following fine-tuning achieves turning a raw text predictor into a genuinely helpful assistant.*

### 3.3 Important components

- The instruction and optional input: the part the model reads but is not graded on.
- The response: the only part that contributes to the loss.
- The prompt template: the fixed text markers or chat template that separate the two.
- The EOS token at the end of every response: it teaches the model to stop.
- The training loop: plain supervised fine-tuning with causal language modelling loss usually through TRL or a framework built on it.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Collect instruction and response pairs that cover many task types: questions, rewriting, extraction, lists, refusals.
> - Wrap each pair in one prompt template and append the EOS token to the response.
> - Tokenise and set the labels of every prompt token to -100 so only response tokens are graded.
> - Fine-tune with causal language modelling loss for one to three epochs usually with LoRA.
> - Evaluate on held-out instructions of task types the model did not see in training.

### 4.2 Internal processing

During training the full sequence (prompt plus response) goes through the model in one forward pass. At every position the model predicts the next token. The cross entropy loss is then averaged only over positions whose label is not -100. So the model is never pushed to predict the instruction itself. It is only pushed to produce the right answer given the instruction. The EOS token at the end gets a label too. That is how the model learns to stop. If you forget it the tuned model tends to answer and then continue with a new made up "### Instruction:" block.

![Instruction and response pairs collected fine-tuning using causal language modeling loss model learning to recognize and act on instructions](../images/instruction-following/1785871914067-389652204.png)

*This flow is exactly how instruction following fine-tuning generalizes from training examples to reliably handling entirely new requests.*

### 4.3 Data flow

The data that flows in is usually a mix of task styles. There are direct commands like "summarise this" and structured requests like "list three reasons" and constrained ones like "reply only with yes or no". There are also multi-step requests and cases where the right answer is a polite refusal. Each style teaches a different part of following instructions. Format constraints in particular are only learned if the training data contains them.

![Types of instructions models learn to follow including direct commands like summarize this and structured requests like list three reasons](../images/instruction-following/1785871915756-195949209.png)

*This is exactly the range of instruction types a well-trained model should reliably handle after instruction following fine-tuning.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The pipeline has four parts. A base model is loaded with Transformers. An instruction dataset is stored as JSONL with prompt and completion fields or with chat messages. A trainer (usually TRL SFTTrainer with a LoRA adapter from PEFT) runs supervised fine-tuning with completion-only loss. The resulting adapter is merged or loaded at serving time behind the same template that was used in training.

![A base model plus instruction dataset fine-tuned using instruction-following pairs understanding and executing diverse instructions deployed as an assistant](../images/instruction-following/1785871917326-554505928.png)

*This end-to-end view is exactly how instruction following fine-tuning turns a base model into a genuinely useful assistant.*

### 5.2 Component interaction

- The previous module covered the frameworks used here: Transformers and PEFT and TRL and the tools built on them.
- The instruction-dataset and prompt-completion-format lessons in Module 4 describe how the training data is stored. The chat-templates lesson explains the template used by chat models.
- The what-is-sft lesson in Module 5 covers the training method. The causal-language-modeling-loss lesson in Module 9 explains the loss and the -100 label.
- The next lesson on chat models extends the same idea from one instruction to multi-turn conversations.

### 5.3 Scalability considerations

Quality scales with diversity far more than with volume. Ten thousand examples of the same three task types generalise worse than two thousand examples spread over fifty task types. Long responses increase sequence length and memory use. Sequence packing (covered in Module 4) helps keep GPU utilisation high when most examples are short.

### 5.4 Where it fits in production

Instruction tuning is the first post-training stage for almost every assistant model. It usually comes before preference optimisation such as DPO or RLHF. In product teams it is also the most common custom fine-tune: start from an instruct model and add a few thousand domain instructions such as internal policy questions or report formats.

---

## 6. Examples

### 6.1 Beginner example

The beginner example shows the single most important detail: which tokens count in the loss. It formats one pair with an Alpaca-style template and prints the tokens that keep their labels.

```python
from transformers import AutoTokenizer

tok = AutoTokenizer.from_pretrained("gpt2")
TEMPLATE = "### Instruction:\n{instruction}\n\n### Response:\n"

instruction = "Give the capital of Karnataka."
response = "Bengaluru"

prompt_ids = tok(TEMPLATE.format(instruction=instruction))["input_ids"]
answer_ids = tok(response)["input_ids"] + [tok.eos_token_id]
labels = [-100] * len(prompt_ids) + answer_ids

print("prompt tokens:", len(prompt_ids))
print("answer tokens:", len(answer_ids))
print("tokens that count in the loss:")
for token_id, label in zip(prompt_ids + answer_ids, labels):
    if label != -100:
        print(" ", repr(tok.decode([token_id])))
```

Output:

```text
prompt tokens: 17
answer tokens: 5
tokens that count in the loss:
  'B'
  'eng'
  'al'
  'uru'
  '<|endoftext|>'
```

### 6.2 Intermediate example

The intermediate example converts raw rows with instruction and input and output fields into the two formats that current trainers expect. One is prompt-completion JSONL. The other is chat messages.

```python
import json

raw = [
    {"instruction": "Summarise this review in one line.", "input": "Delivery was late but the phone works well.", "output": "Late delivery but a good phone."},
    {"instruction": "List three Indian states that border Nepal.", "input": "", "output": "Uttarakhand, Uttar Pradesh and Bihar."},
    {"instruction": "Reply only with yes or no. Is 91 a prime number?", "input": "", "output": "no"},
]

def to_prompt_completion(row):
    prompt = row["instruction"]
    if row["input"]:
        prompt += "\n\n" + row["input"]
    return {"prompt": prompt, "completion": row["output"]}

def to_messages(row):
    pc = to_prompt_completion(row)
    return {"messages": [
        {"role": "user", "content": pc["prompt"]},
        {"role": "assistant", "content": pc["completion"]},
    ]}

with open("train.jsonl", "w") as f:
    for row in raw:
        f.write(json.dumps(to_prompt_completion(row)) + "\n")

print(open("train.jsonl").read().splitlines()[0])
print(json.dumps(to_messages(raw[2])))
```

Output:

```text
{"prompt": "Summarise this review in one line.\n\nDelivery was late but the phone works well.", "completion": "Late delivery but a good phone."}
{"messages": [{"role": "user", "content": "Reply only with yes or no. Is 91 a prime number?"}, {"role": "assistant", "content": "no"}]}
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team building a policy assistant for an insurance company starts from an open instruct model. They write about 3,000 instruction and response pairs from real customer questions and add a few hundred refusals for questions outside the policy. They train a LoRA adapter for two epochs with completion-only loss. Before release they test it on 300 held-out questions phrased in new ways. They also check that it still respects format requests such as "answer in one line".

---

## 7. Code Implementation

### 7.1 Complete implementation

The complete example below fine-tunes the small GPT-2 model on three instruction pairs with completion-only labels and shows its answer before and after. Three pairs are only enough to show the mechanics. Real instruction tuning needs thousands of varied examples. It runs on a laptop CPU in under a minute.

```python
import torch
from transformers import AutoModelForCausalLM, AutoTokenizer

torch.manual_seed(0)
tok = AutoTokenizer.from_pretrained("gpt2")
model = AutoModelForCausalLM.from_pretrained("gpt2")

TEMPLATE = "### Instruction:\n{instruction}\n\n### Response:\n"

pairs = [
    ("Give the capital of Karnataka.", "Bengaluru"),
    ("Convert 2 km to metres.", "2000 metres"),
    ("Reply with one word. What colour is the sky on a clear day?", "Blue"),
]

def encode(instruction, response):
    prompt_ids = tok(TEMPLATE.format(instruction=instruction))["input_ids"]
    answer_ids = tok(response)["input_ids"] + [tok.eos_token_id]
    input_ids = torch.tensor([prompt_ids + answer_ids])
    labels = torch.tensor([[-100] * len(prompt_ids) + answer_ids])
    return input_ids, labels

def answer(instruction):
    ids = tok(TEMPLATE.format(instruction=instruction), return_tensors="pt")
    out = model.generate(**ids, max_new_tokens=10, do_sample=False, pad_token_id=tok.eos_token_id)
    return tok.decode(out[0][ids["input_ids"].shape[1]:], skip_special_tokens=True).strip()

model.eval()
print("before:", repr(answer("Give the capital of Karnataka.")))

optimizer = torch.optim.AdamW(model.parameters(), lr=5e-5)
model.train()
for epoch in range(4):
    total = 0.0
    for instruction, response in pairs:
        input_ids, labels = encode(instruction, response)
        loss = model(input_ids=input_ids, labels=labels).loss
        loss.backward()
        optimizer.step()
        optimizer.zero_grad()
        total += loss.item()
    print(f"epoch {epoch + 1} mean loss {total / len(pairs):.2f}")

model.eval()
print("after:", repr(answer("Give the capital of Karnataka.")))
```

Output:

```text
before: 'The capital of Karnataka is the capital of'
epoch 1 mean loss 8.26
epoch 2 mean loss 3.53
epoch 3 mean loss 1.66
epoch 4 mean loss 0.83
after: 'Bengaluru'
```

### 7.2 Code explanation

- TEMPLATE is the fixed prompt layout. The same string must be used later at inference time.
- encode builds input_ids from prompt plus answer and sets every prompt label to -100. PyTorch's cross entropy ignores -100 so only the answer and the EOS token are graded.
- Before training GPT-2 just continues the text. After a few passes it answers the instruction and stops because it learned the EOS token.
- The loss drops quickly because three examples are easy to memorise. That is exactly why real runs evaluate on held-out instructions and not on training loss.

### 7.3 Best coding practices

- Use one template everywhere: training and evaluation and serving. With chat models prefer tokenizer.apply_chat_template over hand-written markers.
- Always append the EOS token to the response.
- Mask the prompt tokens. In current TRL releases SFTTrainer does this for prompt-completion datasets by default (completion_only_loss). For chat data you can set assistant_only_loss=True.
- Keep a held-out set of instruction types that never appear in training to measure real generalisation.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers loads the model and tokenizer. PEFT adds LoRA adapters. TRL provides SFTTrainer and SFTConfig for the training loop.
- Hugging Face Datasets loads JSONL or Hub datasets. Public instruction sets include Stanford Alpaca (about 52K examples generated with an OpenAI model) and Databricks Dolly 15K (written by employees) and FLAN collections.

### 8.2 Frameworks

Unsloth and Axolotl and LLaMA-Factory from the previous module all wrap the same SFT step. They take a dataset path and a template name in a config file and handle masking and packing and LoRA for you.

### 8.3 Tools

Argilla and Label Studio are common tools for writing and reviewing instruction data by hand. Synthetic data generation (covered in Module 3) with a stronger model is common too. In that case deduplication and human review of a sample are essential.

### 8.4 When to use each

Use instruction tuning when you start from a base model or when an instruct model does not follow your domain's formats and rules even with good prompts. If a well written prompt with a few examples already works then you may not need to fine-tune at all.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- It turns a raw text predictor into a model that answers requests and stops when done.
- It generalises to unseen instructions when the training set covers many task types.
- It is cheap compared with pretraining. A LoRA run on a few thousand examples fits on one GPU.

### 9.2 Drawbacks

- Narrow or repetitive training instructions limit generalisation to new request types.
- It teaches the model to imitate the responses it saw. It does not by itself teach which of two answers people prefer. Preference optimisation handles that.
- Low quality or wrong responses in the data are learned just as faithfully as good ones.

### 9.3 Trade-offs

Heavy instruction tuning on a narrow domain can reduce the model's general skills. This is often called catastrophic forgetting. Mixing some general instruction data into a domain dataset is the usual compromise.

### 9.4 Common mistakes

- Computing the loss on the prompt as well as the response. The model then spends capacity learning to write instructions.
- Forgetting the EOS token so the model never stops.
- Training with one template and serving with another.
- Measuring success only on training-like prompts.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is a curated dataset of a few thousand to a few hundred thousand examples. It covers many task types and lengths and includes refusals. It is deduplicated and checked for contamination with evaluation sets. Training runs for one to three epochs.

### 10.2 Optimization techniques

Follow instruction tuning with preference optimisation such as DPO (covered in Module 14) when tone and helpfulness matter. Use LoRA or QLoRA to keep cost low and sequence packing to speed up training on short examples.

### 10.3 Performance recommendations

Evaluate on held-out instructions phrased differently from the training data. Include format checks such as "answer in one word" or "return JSON" because these are easy to verify automatically.

---

## 11. Real Company Usage

### 11.1 Google FLAN

Google's FLAN work (2021) and the later Flan-T5 and Flan-PaLM models (2022) showed that instruction tuning on a large mixture of tasks improves zero-shot performance on tasks held out from training.

### 11.2 OpenAI InstructGPT

OpenAI's InstructGPT paper (2022) describes supervised fine-tuning on human-written demonstrations as the first step. Reward modelling and PPO came after it. This three-stage recipe shaped most later chat models.

### 11.3 Meta Llama and LIMA

Meta's Llama 2 paper describes supervised fine-tuning of Llama 2-Chat before RLHF. Meta's LIMA paper argued that a small set of high quality examples can be enough for good instruction following.

### 11.4 Databricks Dolly

Databricks released Dolly 2.0 in 2023 along with databricks-dolly-15k. It is a dataset of about 15,000 instruction and response pairs written by its employees and licensed for commercial use.

### 11.5 Amazon Bedrock

Amazon Bedrock offers model customisation where you upload JSONL training data in a prompt and completion style format and fine-tune supported foundation models.

### 11.6 Microsoft Orca

Microsoft Research's Orca paper (2023) instruction-tuned a 13B model on step by step explanations produced by a larger model. Azure OpenAI also offers supervised fine-tuning with chat formatted JSONL.

### 11.7 Production architecture

A typical assistant pipeline is: pretrained base model then instruction tuning (SFT) then preference optimisation then safety evaluation then deployment with the same chat template used in training.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small instruction-tuning run end to end. Write 30 to 50 instruction and response pairs for one domain you know well such as railway ticket queries. Include format constraints and a few refusals. Then train a small model with completion-only loss and compare its answers before and after.

### 12.2 Step-by-step implementation

1. Write the pairs as JSONL with prompt and completion fields like the intermediate example.
2. Keep 10 pairs aside as a held-out test set. Rephrase them so they do not match training prompts.
3. Train GPT-2 or a small instruct model using the masking code from section 7. Or train with TRL SFTTrainer with a LoRA config.
4. Generate answers for the held-out prompts before and after training and note which instruction types improved.

### 12.3 Production-ready approach

A production version adds deduplication and a held-out evaluation set and LoRA training through TRL or Axolotl. It logs the template and data version with each run. It runs a preference optimisation stage if response quality must be tuned further.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common bug is a model that answers and then keeps going with a new invented instruction. This almost always means the EOS token was missing from training responses or the pad token was set to EOS and then masked out of the labels.

### 13.2 Debugging techniques

Decode one tokenised training example and print which tokens have labels. This catches template mismatches and wrong masking before you spend GPU hours. If the model ignores new phrasings add more varied paraphrases of the same tasks.

### 13.3 Monitoring

Track format compliance rates in production such as the share of answers that are valid JSON when JSON was requested. Watch for answers that are cut off or run past the expected end.

### 13.4 Logging

Log the dataset version and template name and the number of examples per task type and the training config for every tuned model. Then a regression can be traced back to a data change.

### 13.5 Security

Review training data for harmful instructions with compliant answers. The model will learn to comply with similar requests. Include examples of correct refusals for out-of-scope or unsafe requests.

### 13.6 Cost optimization

LoRA or QLoRA training on a few thousand short examples usually costs a few GPU hours. Spend effort on data quality instead of more epochs or more data of the same kind.

---

## 14. Summary

### 14.1 Key takeaways

- Instruction tuning is supervised fine-tuning on instruction and response pairs with loss computed only on the response.
- The EOS token and a consistent template are what make the model stop and behave the same way at serving time.
- Task diversity matters more than dataset size for generalising to new requests.

### 14.2 Important points to remember

- Set prompt labels to -100 and append EOS to every response.
- Evaluate on held-out instruction types and not on training loss.
- Follow with preference optimisation for helpfulness and safety.
- The next lesson covers chat models which extend this to multi-turn conversations.

### 14.3 Quick revision

Instruction tuning trains a base model on instruction and response pairs. The loss covers only the response and every response ends with EOS. Diverse tasks and one consistent template give a model that follows new requests and stops when done. The next lesson covers chat models and multi-turn fine-tuning.

