# Instruction Dataset

*AI Engineer › Fine-Tuning › Dataset Preparation for LLMs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/instruction-dataset

This module moves from general dataset work to the exact formats that fine-tuning data takes for large language models. The first format is the instruction dataset. Each example pairs an instruction with the response a model should learn to produce.

![An instruction describing what to do paired together with a response giving the desired output](../images/instruction-dataset/1785860308177-213270931.png)

*This is exactly what an instruction dataset is: instructions paired directly with the responses a model should learn to give.*

---

## 1. Introduction

### 1.1 What is it?

An instruction dataset is a collection of training examples where each example has three parts. The instruction says what to do in plain language. The optional input gives extra context such as a paragraph to summarise or a review to classify. The output is the exact response you want the model to give. This three field layout was made popular by the Stanford Alpaca dataset and many tools still read it directly.

### 1.2 Why does it exist?

A pretrained base model has only learned to continue text. Give it "Write a haiku about the monsoon" and it may continue with more questions or a list of other prompts because that is what similar text on the web looks like. Fine-tuning on thousands of instruction and response pairs teaches it a new habit. When it sees a request it should answer that request. Google's FLAN work in 2021 and OpenAI's InstructGPT work in 2022 both showed that this kind of training makes a model follow instructions it never saw during training.

### 1.3 Why should you learn it?

Almost every supervised fine-tuning job you will run as an AI engineer starts with an instruction dataset. The model copies what it sees. That means its tone and length and accuracy and even its mistakes come from your examples. Meta's LIMA paper in 2023 fine-tuned a 65 billion parameter model on only 1,000 carefully chosen examples and got strong results. Quality and coverage matter far more than raw size and that skill sits with the person who builds the data.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A new employee learns their job faster from clear examples pairing a specific request with exactly how it should be handled rather than vague general advice. An instruction dataset gives a model this same kind of clear paired learning material.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A model that has never seen clear examples of instructions paired with good responses often struggles to follow new instructions reliably an instruction dataset solves this by providing exactly that pairing.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The previous module on dataset fundamentals covered collecting and cleaning and deduplicating data in general. This module gets specific about the formats a fine-tuning job actually reads. The instruction dataset comes first because the question answer and conversation formats in the next lessons are variations of it.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Instruction | A plain language description of the task the model should perform |
| Input | Optional extra context the task works on such as a paragraph or a review. It is an empty string when the instruction is self contained |
| Output (response) | The exact text the model should learn to produce for that instruction and input |
| Base model | A pretrained model that only continues text and has not been taught to follow requests |
| Instruction tuning | Supervised fine-tuning of a base model on instruction and response pairs so it learns to follow requests |
| Alpaca format | The common instruction plus input plus output JSON layout used by the Stanford Alpaca dataset |
| Task mix | The share of each task type such as summarising or classifying or writing inside the dataset |

### 3.2 Fundamental principles

Raw web text has no clear task structure. An instruction dataset gives every example a clear task and one desired answer. Three principles follow from this. First the model imitates the outputs closely so a sloppy answer teaches sloppiness. Second variety beats volume because many phrasings of many task types teach the general skill of following instructions while thousands of near copies teach one narrow trick. Third the instruction and the response play different roles in training. The trainer usually computes the loss only on the response tokens so the model learns to answer rather than to repeat the question. You will see how that masking works in the tokenization pipeline lesson.

![Raw text with no clear task structure compared with an instruction dataset providing a clear task and desired response](../images/instruction-dataset/1785860310039-770948340.png)

*This comparison is exactly why instruction datasets matter: they give a model concrete structured examples of task and response together.*

### 3.3 Important components

- Instructions covered in this lesson as the task description a model needs to follow.
- Responses covered here as the desired output for each instruction.
- Instruction tuning covered here as the training approach this dataset format actually supports.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Identify the desired model behavior across a range of tasks.
> - Write instructions covering that behavior.
> - Write correct responses for each instruction.
> - Combine them into an instruction dataset ready for training.

### 4.2 Internal processing

Under the hood each example is turned into one training string. A prompt template wraps the instruction and input in fixed markers such as "### Instruction:" and "### Response:" and the output is appended after the response marker. The model then learns to predict the output tokens that follow the prompt. Because the template is fixed the model also learns where its answer should begin and end. The same template must be used again at inference time or the model will see a layout it was never trained on.

![Desired model behavior driving instructions written correct responses written for each producing a ready instruction dataset](../images/instruction-dataset/1785860311633-756257677.png)

*This flow is exactly the standard instruction dataset creation pattern working from desired behavior down to concrete instruction and response pairs.*

### 4.3 Data flow

Data flows through a few clear stages. Seed instructions are written by people or collected from real user requests. They are expanded with paraphrases and new task types often with help from a stronger model. Responses are written or generated and then reviewed. The examples are validated so that no instruction or output is empty and then deduplicated. Finally they are checked for task mix and saved as JSONL for training. Good datasets at the end of this flow have varied phrasing and a wide range of task types and consistently high quality responses.

![Good instruction datasets including varied instruction phrasing a range of task types and consistently high quality responses](../images/instruction-dataset/1785860313257-851140960.png)

*These are exactly the qualities that make an instruction dataset genuinely effective for teaching a model to follow instructions well.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Instructions form an instruction dataset used for instruction tuning so the model learns to follow instructions well.

![Instructions forming an instruction dataset used for instruction tuning teaching the model to follow instructions well](../images/instruction-dataset/1785860314824-862121554.png)

*This end-to-end view is exactly how the instruction dataset fits within the broader dataset preparation covered throughout this module.*

### 5.2 Component interaction

- The next lesson covers the question answer dataset which is an instruction dataset focused on giving direct answers to questions.
- The conversation dataset lesson extends the idea from one instruction and one response to many turns of dialogue.
- The chat templates lesson in this module shows how instructions are wrapped in the special tokens that a specific model expects.
- Module 5 on supervised fine-tuning shows how a trainer consumes this dataset to actually update the model weights.

### 5.3 Scalability considerations

Scaling an instruction dataset is mostly about coverage and not count. Track the task mix as the dataset grows. If 70 percent of examples are summarisation the model will be excellent at summaries and weak at everything else. Deduplicate near copies across the whole set because synthetic generation tends to repeat itself. Keep a held out evaluation split that never overlaps the training instructions.

### 5.4 Where it fits in production

In production an instruction dataset is versioned like code. A typical team keeps a small human written gold set plus a larger synthetic set. Each example records its source and task type and review status. Every training run is tied to a dataset version so a quality drop can be traced back to the data that caused it.

---

## 6. Examples

### 6.1 Beginner example

A beginner example is a single summarisation pair. The instruction asks for a one sentence summary. The input holds the paragraph. The output holds the summary.

```json
{
  "instruction": "Summarise the text in one sentence.",
  "input": "UPI lets users send money instantly between bank accounts using a phone number or a UPI ID.",
  "output": "UPI enables instant bank to bank transfers using just a phone number or UPI ID."
}
```

### 6.2 Intermediate example

An intermediate dataset mixes task types. Some examples use the input field and some leave it empty because the instruction is self contained.

```json
{"instruction":"Classify the sentiment of this review as positive or negative.","input":"The delivery was late and the food was cold.","output":"negative"}
{"instruction":"Write a polite two line reply declining a meeting on Friday.","input":"","output":"Thank you for the invite. I am not available on Friday but would be happy to meet early next week."}
{"instruction":"Extract the city from this address.","input":"Flat 12, MG Road, Bengaluru 560001","output":"Bengaluru"}
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A support team fine-tunes a model for a fintech app. It collects real customer requests from tickets and removes personal data. It groups them into task types such as refund status and KYC questions and complaint replies. Agents write or review the ideal response for each one. The final dataset holds a few thousand examples with a tracked task mix and a separate test set of requests the model never saw.

---

## 7. Code Implementation

### 7.1 Complete implementation

The code below builds a small Alpaca style dataset. It drops examples with an empty output and removes exact duplicates. It prints the task mix and saves the clean set as JSONL. Finally it renders one example with the Alpaca prompt template so you can see the exact text the model trains on.

```python
import json
from collections import Counter

ALPACA_WITH_INPUT = (
    "Below is an instruction that describes a task, paired with an input that provides further context. "
    "Write a response that appropriately completes the request.\n\n"
    "### Instruction:\n{instruction}\n\n### Input:\n{input}\n\n### Response:\n"
)
ALPACA_NO_INPUT = (
    "Below is an instruction that describes a task. "
    "Write a response that appropriately completes the request.\n\n"
    "### Instruction:\n{instruction}\n\n### Response:\n"
)

raw = [
    {"task": "summarise", "instruction": "Summarise the text in one sentence.",
     "input": "UPI lets users send money instantly between bank accounts using a phone number or a UPI ID.",
     "output": "UPI enables instant bank to bank transfers using just a phone number or UPI ID."},
    {"task": "classify", "instruction": "Classify the sentiment of this review as positive or negative.",
     "input": "The delivery was late and the food was cold.",
     "output": "negative"},
    {"task": "write", "instruction": "Write a polite two line reply declining a meeting on Friday.",
     "input": "",
     "output": "Thank you for the invite. I am not available on Friday but would be happy to meet early next week."},
    {"task": "classify", "instruction": "Classify the sentiment of this review as positive or negative.",
     "input": "The delivery was late and the food was cold.",
     "output": "negative"},
    {"task": "translate", "instruction": "Translate to Hindi: Good morning", "input": "", "output": ""},
]

def is_valid(ex):
    return bool(ex["instruction"].strip()) and bool(ex["output"].strip())

def build_dataset(rows):
    seen, clean, dropped = set(), [], Counter()
    for ex in rows:
        if not is_valid(ex):
            dropped["empty output"] += 1
            continue
        key = (ex["instruction"].strip().lower(), ex["input"].strip().lower())
        if key in seen:
            dropped["duplicate"] += 1
            continue
        seen.add(key)
        clean.append(ex)
    return clean, dropped

def to_training_text(ex):
    template = ALPACA_WITH_INPUT if ex["input"] else ALPACA_NO_INPUT
    prompt = template.format(instruction=ex["instruction"], input=ex["input"])
    return prompt, ex["output"]

dataset, dropped = build_dataset(raw)
print("kept:", len(dataset), "dropped:", dict(dropped))
print("task mix:", dict(Counter(ex["task"] for ex in dataset)))

with open("instructions.jsonl", "w", encoding="utf-8") as f:
    for ex in dataset:
        f.write(json.dumps({k: ex[k] for k in ("instruction", "input", "output")}, ensure_ascii=False) + "\n")

prompt, target = to_training_text(dataset[1])
print(prompt + target)
```

```text
kept: 3 dropped: {'duplicate': 1, 'empty output': 1}
task mix: {'summarise': 1, 'classify': 1, 'write': 1}
Below is an instruction that describes a task, paired with an input that provides further context. Write a response that appropriately completes the request.

### Instruction:
Classify the sentiment of this review as positive or negative.

### Input:
The delivery was late and the food was cold.

### Response:
negative
```

### 7.2 Code explanation

- is_valid rejects any example with an empty instruction or an empty output. The Hindi translation example has no output so it is dropped.
- build_dataset lowercases the instruction and input to build a key and skips any example whose key was already seen. The repeated sentiment example is removed here.
- The Counter on the task field shows the task mix. The task field is metadata for you and is not written to the training file.
- to_training_text picks the template with or without the Input section and returns the prompt and the target separately so a trainer can mask the prompt tokens.
- The JSONL file keeps only instruction and input and output which is the layout most fine-tuning tools accept.

### 7.3 Best coding practices

- Cover a genuinely diverse range of task types and phrasings and check the mix with a simple count.
- Review response quality carefully because the model imitates exactly what it sees.
- Keep metadata such as task type and source next to each example but out of the training text.
- Use one prompt template for training and inference and keep it in code rather than copying it by hand.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face datasets loads and maps and filters instruction datasets and pushes them to the Hub.
- Public instruction datasets such as Stanford Alpaca (52,000 examples) and Databricks Dolly 15k and OpenAssistant OASST1 and AI2 Tulu 3 SFT mixture are good references for format and variety.
- Distilabel and similar tools generate and judge synthetic instruction data with a stronger model.

### 8.2 Frameworks

Training frameworks such as Hugging Face TRL with its SFTTrainer and Axolotl and LLaMA-Factory and Unsloth all read instruction data from JSON or JSONL. Most of them accept the Alpaca layout or a conversational messages layout directly through a config setting.

### 8.3 Tools

Simple scripts with pandas or Counter cover most diversity checks. Embedding based clustering with sentence-transformers helps find near duplicates and gaps in task coverage when the dataset grows past a few thousand examples.

### 8.4 When to use each

Use an instruction dataset when the goal is to teach a model to follow varied single turn requests. Use a question answer dataset when every example is a question with a factual answer. Use a conversation dataset when the model must handle multi turn chat. Always check the licence of a public dataset before commercial use. Alpaca is released for non commercial use only while Dolly 15k allows commercial use.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Instruction datasets directly teach a model to follow instructions reliably.
- A diverse instruction dataset generalizes well across many different real-world requests.

### 9.2 Drawbacks

- Building a genuinely diverse high quality instruction dataset takes real effort.
- A narrow instruction dataset can leave a model weak on instruction types it never saw.

### 9.3 Trade-offs

Instruction datasets trade the effort of covering genuine diversity for a model that generalizes well across real instructions.

### 9.4 Common mistakes

- Building an instruction dataset that covers only one narrow task type.
- Not reviewing response quality so the model learns from flawed examples.
- Mixing different prompt templates across examples so the model learns an inconsistent layout.
- Letting evaluation instructions leak into the training set which makes test scores look better than they are.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice is to build instruction datasets with diverse phrasing and task types and to keep a held out evaluation set. Teams document each dataset with its sources and licence and known gaps.

### 10.2 Optimization techniques

Combine human written and synthetically generated instructions to scale diversity cheaply. The self-instruct method starts from a small seed set and asks a strong model to write new instructions and answers. Filter the generated data hard because generated sets contain duplicates and wrong answers.

### 10.3 Performance recommendations

Review a random sample of a few hundred responses for quality before you commit to a full training run. A short pilot run on a small slice of the data often shows formatting problems before they waste GPU hours.

---

## 11. Real Company Usage

### 11.1 Google

Google's FLAN research fine-tuned models on many NLP tasks rewritten as natural language instructions. The 2022 Flan collection grew this to more than 1,800 tasks and showed that more task variety improved results on unseen tasks.

### 11.2 OpenAI

OpenAI's InstructGPT paper (2022) describes a supervised step where human labellers wrote demonstrations for prompts. This demonstration set was an instruction dataset and came before the reinforcement learning step.

### 11.3 Meta

Meta's LIMA paper (2023) showed that about 1,000 carefully curated prompt and response pairs were enough to make a large base model follow instructions well. It is a strong argument for quality over quantity.

### 11.4 Stanford

Stanford's Alpaca project (2023) generated 52,000 instruction examples with the self-instruct method using an OpenAI model and fine-tuned LLaMA 7B on them. Its instruction plus input plus output layout became a de facto standard.

### 11.5 Databricks

Databricks released Dolly 15k in 2023. It contains about 15,000 instruction and response pairs written by its own employees and is licensed for commercial use.

### 11.6 Microsoft

Microsoft's Orca research (2023) built instruction data that included step by step explanations from a stronger model. It showed that richer responses can teach a smaller model better reasoning than short answers.

### 11.7 Production architecture

A typical production system keeps the instruction dataset in versioned storage. A pipeline validates and deduplicates new examples and reports the task mix. A fine-tuning job then reads a pinned version and the evaluation set stays separate.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small instruction dataset of at least 30 examples that covers at least three task types such as summarising and classifying and extracting. Save it as Alpaca style JSONL and produce a short report of the task mix.

### 12.2 Step-by-step implementation

1. Write at least ten instructions for each of three distinct task types and vary the phrasing.
2. Write a correct high quality response for each instruction and use the input field only where context is needed.
3. Run the validation and deduplication code from section 7 on your examples.
4. Print the task mix and fix any type that has fewer examples than the others.
5. Render three random examples with the prompt template and read them as the model would see them.

### 12.3 Production-ready approach

A production ready version stores each example with its source and task type and reviewer. It runs validation and deduplication in CI whenever the dataset changes. It keeps a held out test set and records the dataset version used by every training run.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is an instruction dataset that is accidentally narrow and covers far fewer task types than intended. Others are empty outputs that slip through and inputs that are null instead of an empty string and a prompt template at inference time that differs from the one used in training.

### 13.2 Debugging techniques

When a model struggles with a specific instruction type check whether the training data contains enough examples of that type. Then render a few training examples with the template and read them yourself to confirm the text is what you expect.

### 13.3 Monitoring

Track the distribution of task types within an instruction dataset watching for unintended gaps.

### 13.4 Logging

Log the source and task type of every instruction example for later review and analysis.

### 13.5 Security

Review instructions and responses for any sensitive content before they enter the training dataset.

### 13.6 Cost optimization

Combine human-written and synthetic instructions to build a diverse dataset more cost-effectively.

---

## 14. Summary

### 14.1 Key takeaways

- An instruction dataset pairs instructions with the responses a model should learn to produce.
- Diversity in instruction phrasing and task types is essential for good generalization.
- Instruction datasets are the foundation of instruction tuning.

### 14.2 Important points to remember

- Cover genuinely diverse instruction types and phrasing.
- Review response quality carefully since the model imitates exactly what it sees.
- Use the same prompt template for training and inference.
- The next lesson covers the question answer dataset which focuses on direct answers to questions.

### 14.3 Quick revision

An instruction dataset pairs diverse instructions with high quality responses forming the foundation of instruction tuning. The next lesson covers the question answer dataset a specific form focused on direct answers.

