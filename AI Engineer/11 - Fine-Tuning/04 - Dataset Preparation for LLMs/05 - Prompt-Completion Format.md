# Prompt Completion Format

*AI Engineer › Fine-Tuning › Dataset Preparation for LLMs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/prompt-completion-format

The previous lesson covered chat templates which format conversations with roles and special tokens. This lesson covers the prompt completion format. It is a simpler structure for single exchanges where each example is just an input text and the text that should follow it.

![A prompt as the input text paired directly with a completion as the text to generate](../images/prompt-completion-format/1785860700670-390322886.png)

*This is exactly what the prompt completion format is: a simple direct pairing of input text with the output text a model should generate.*

---

## 1. Introduction

### 1.1 What is it?

The prompt completion format stores each example as two fields. The prompt is the input text the model reads. The completion is the text the model should generate right after it. A typical record looks like {"prompt": "...", "completion": "..."}. There are no roles and no history. The model simply learns to continue the prompt with the completion.

### 1.2 Why does it exist?

This format exists because a language model at its core predicts what text comes next. Many tasks fit that shape directly such as classifying a review or extracting a field or converting text to SQL. They need no system message and no turns. The format was the original way to fine-tune GPT-3 models through the OpenAI API and it is still the natural fit when you fine-tune a base model for one narrow task.

### 1.3 Why should you learn it?

Many tools still accept prompt completion data and many evaluation harnesses score models this way. It also makes one key idea very clear. The loss is computed only on the completion so the model learns to produce the answer and not to repeat the prompt. That same idea sits under every chat format too.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A fill-in-the-blank exercise gives you a prompt and expects one specific completion without needing any back-and-forth conversation. The prompt completion format captures fine-tuning data in this same simple direct way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A task such as tagging support tickets with a category does not need roles or a system message. Wrapping every ticket in a chat template adds tokens and complexity for no gain. The prompt completion format gives a smaller and more direct dataset for such single step tasks.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Chat templates from the previous lesson handle roles and multi turn structure. The prompt completion format is the simpler choice when a task has one input and one output. When you fine-tune an instruct model you can still keep prompt and completion fields but store each as a list of messages so the chat template is applied. Hugging Face TRL calls this a conversational prompt completion dataset.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Prompt | The input text given to the model |
| Completion | The text the model should learn to generate right after the prompt |
| Separator | A fixed string at the end of every prompt such as "\nSentiment:" that tells the model where the answer starts |
| Stop sequence | A token or string that marks the end of the completion such as the end of sequence token |
| Completion only loss | Training where the loss is computed on completion tokens only and prompt tokens are masked |
| Single exchange | A task with one input and one output and no conversation history |

### 3.2 Fundamental principles

A chat template handles roles and multi turn history while the prompt completion format offers a single input and output pair. Three principles make this format work. Every prompt should end with the same separator so the model always knows where the answer begins. Every completion should end with a stop token so the model learns when to stop. Only completion tokens should carry the loss.

![A chat template with multiple roles and multi-turn structure compared with prompt completion offering a simple single input and output pair](../images/prompt-completion-format/1785860702775-767378213.png)

*This comparison is exactly why the prompt completion format still has a place: many tasks genuinely do not need multi-turn complexity.*

### 3.3 Important components

- The prompt covered in this lesson as the input text given to the model.
- The completion covered here as the output text the model should learn to generate.
- Single exchange tasks covered here as what this format is genuinely well suited for.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Identify a single exchange task with one input and one desired output.
> - The input text becomes the prompt.
> - The desired output becomes the completion.
> - Together they form a simple prompt completion example.

### 4.2 Internal processing

During training the prompt and completion are tokenized and joined into one sequence. The labels for the prompt tokens are set to -100 which tells PyTorch cross entropy to ignore them. The labels for the completion tokens are the tokens themselves. An end of sequence token is appended to the completion so the model learns to stop. At inference you send only the prompt with its separator and the model generates the completion.

![A single exchange with input text becoming the prompt desired output becoming the completion forming a simple example](../images/prompt-completion-format/1785860704362-815425571.png)

*This flow is exactly the standard prompt completion pattern keeping the structure as simple and direct as the task actually needs.*

### 4.3 Data flow

This format suits single step tasks such as classification and extraction and short text transformations and completion of partial text. Data usually flows from a labelled table such as a CSV with input and label columns. A script builds the prompt with a fixed pattern and the completion from the label and writes one JSON object per line.

![The prompt completion format well suited for simple text completion single turn exchanges and tasks without genuine multi-turn need](../images/prompt-completion-format/1785860706017-587183536.png)

*These are exactly the situations where this simpler format is the right choice over a full chat template.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A prompt forms a prompt completion dataset used to fine-tune a model on these pairs so it generates the expected completion.

![A prompt forming a prompt completion dataset fine-tuning a model to generate the expected completion](../images/prompt-completion-format/1785860707548-304819588.png)

*This end-to-end view is exactly how the prompt completion format fits within the broader dataset preparation covered throughout this module.*

### 5.2 Component interaction

- The next lesson covers the JSONL format which is the file layout most prompt completion and chat datasets are saved in.
- It is the simpler alternative to the chat templates from the previous lesson for single exchange tasks.
- The question answer dataset from earlier in this module is often stored as prompt completion pairs.
- The tokenization pipeline lesson shows in more detail how prompt tokens are masked with -100.

### 5.3 Scalability considerations

The format scales simply because every example is independent with no history to manage. Short examples also pack well into fixed length sequences which the sequence packing lesson covers. Keep the prompt pattern fixed across the whole dataset so the model does not have to learn many layouts.

### 5.4 Where it fits in production

In production this format is used for narrow tasks such as routing tickets and extracting fields and classifying documents. It is common when a small base model is fine-tuned to replace a larger general model for one high volume job.

---

## 6. Examples

### 6.1 Beginner example

A beginner example is a text completion where the prompt is the start of a sentence and the completion finishes it.

```json
{"prompt":"The capital of Karnataka is","completion":" Bengaluru."}
```

### 6.2 Intermediate example

An intermediate example is a classification dataset. Every prompt ends with the same separator and every completion starts with a space and holds only the label.

```json
{"prompt":"Ticket: My UPI payment failed but money was debited.\nCategory:","completion":" payments"}
{"prompt":"Ticket: I cannot log in after changing my phone.\nCategory:","completion":" account"}
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A lending company routes thousands of customer emails a day. It fine-tunes a small base model on about 20,000 prompt completion pairs where the prompt is the email followed by "\nTeam:" and the completion is one of eight team names. Because the completion is one or two tokens the model is fast and cheap to serve and accuracy is measured with a simple exact match on the label.

---

## 7. Code Implementation

### 7.1 Complete implementation

The code below builds prompt completion pairs with a fixed separator and a leading space in the completion. It then tokenizes one example with the GPT-2 tokenizer and masks the prompt tokens with -100 so only the completion and the end token are trained.

```python
import json
from transformers import AutoTokenizer

SEPARATOR = "\nSentiment:"

def make_example(review, label):
    return {"prompt": f"Review: {review.strip()}{SEPARATOR}", "completion": f" {label}"}

rows = [
    ("Delivery was quick and the phone works perfectly.", "positive"),
    ("The charger stopped working in two days.", "negative"),
]
dataset = [make_example(review, label) for review, label in rows]
for ex in dataset:
    print(json.dumps(ex))

tokenizer = AutoTokenizer.from_pretrained("gpt2")

def tokenize(ex):
    prompt_ids = tokenizer(ex["prompt"])["input_ids"]
    completion_ids = tokenizer(ex["completion"])["input_ids"] + [tokenizer.eos_token_id]
    input_ids = prompt_ids + completion_ids
    labels = [-100] * len(prompt_ids) + completion_ids
    return input_ids, labels

input_ids, labels = tokenize(dataset[0])
print("total tokens:", len(input_ids), "trained tokens:", sum(l != -100 for l in labels))
print("completion tokens:", tokenizer.convert_ids_to_tokens([l for l in labels if l != -100]))
print("' positive' ->", tokenizer.tokenize(" positive"), "| 'positive' ->", tokenizer.tokenize("positive"))
```

```text
{"prompt": "Review: Delivery was quick and the phone works perfectly.\nSentiment:", "completion": " positive"}
{"prompt": "Review: The charger stopped working in two days.\nSentiment:", "completion": " negative"}
total tokens: 17 trained tokens: 2
completion tokens: ['Ġpositive', '<|endoftext|>']
' positive' -> ['Ġpositive'] | 'positive' -> ['positive']
```

### 7.2 Code explanation

- make_example builds the prompt from a fixed pattern ending in the separator and puts the label after a single space in the completion.
- tokenize tokenizes the prompt and completion separately and appends the end of sequence token to the completion.
- labels uses -100 for every prompt token so only 2 of the 17 tokens carry loss which are the label and the end token.
- The last line shows why the leading space matters. GPT-2 tokenizes " positive" and "positive" as different tokens and the version with a space is the one that naturally follows a colon.

### 7.3 Best coding practices

- Use one prompt pattern and one separator across the whole dataset.
- Start completions with a space when the tokenizer treats a leading space as part of the word as GPT style tokenizers do.
- Append an end of sequence token so the model learns to stop.
- Use this format for single exchange tasks and switch to messages when the model is an instruct model or needs history.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face TRL SFTTrainer accepts datasets with prompt and completion columns and computes loss on the completion only by default.
- Hugging Face datasets maps a labelled CSV into prompt and completion columns in a few lines.
- Axolotl and LLaMA-Factory support completion style datasets through their dataset config.

### 8.2 Frameworks

Hosted fine-tuning services differ. The OpenAI API now fine-tunes its chat models with the messages format and keeps prompt completion only for its older babbage-002 and davinci-002 models. Amazon Bedrock uses prompt and completion JSONL for customising some text models. Always check the current format in the provider's documentation.

### 8.3 Tools

Small scripts convert between formats. A prompt completion pair becomes a chat example by putting the prompt in a user message and the completion in an assistant message. Going the other way you apply a chat template to the user turn to build the prompt.

### 8.4 When to use each

Use the prompt completion format for single exchange tasks on a base model. Use conversational prompt completion when fine-tuning an instruct model on single exchanges. Use a full chat dataset with a chat template for multi turn conversation.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- The prompt completion format is simple direct and widely supported.
- It avoids unnecessary complexity for tasks that genuinely do not need multi-turn structure.

### 9.2 Drawbacks

- It cannot naturally represent multi turn conversation history.
- It is a poor fit for instruct models which expect their own chat template.
- Small formatting details such as the separator and leading spaces affect results and are easy to get wrong.

### 9.3 Trade-offs

The prompt completion format trades multi-turn flexibility for simplicity in genuinely single-exchange tasks.

### 9.4 Common mistakes

- Using this format for a task that needs conversation history.
- Changing the prompt pattern or separator between examples.
- Forgetting the end of sequence token so the model keeps generating after the answer.
- Training on the prompt tokens as well so the model wastes capacity learning to repeat inputs.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice uses the prompt completion format for narrow single exchange tasks on base models and the messages format for chat models.

### 10.2 Optimization techniques

Keep the prompt pattern and separator fixed across the dataset and compute loss on the completion only for a cleaner training signal.

### 10.3 Performance recommendations

Before training decode a tokenized example and check where the masked part ends and the trained part begins. Then check that the end of sequence token is present.

---

## 11. Real Company Usage

### 11.1 Google

Google's earlier Vertex AI tuning for PaLM text models used JSONL records with input_text and output_text fields. This is the prompt completion layout under other names. Tuning for Gemini models uses a chat style layout.

### 11.2 OpenAI

OpenAI's original GPT-3 fine-tuning API (2021) took JSONL files of prompt and completion pairs and recommended a fixed separator at the end of each prompt and a leading space in each completion. Its newer chat models are fine-tuned with the messages format.

### 11.3 Hugging Face

Hugging Face TRL defines prompt completion as one of its standard dataset types for SFTTrainer and masks the prompt from the loss by default.

### 11.4 EleutherAI

EleutherAI's lm-evaluation-harness scores many benchmarks in a prompt completion way. It feeds a context and measures how likely the model finds each candidate continuation.

### 11.5 Amazon

Amazon Bedrock model customisation accepts JSONL files of prompt and completion pairs for fine-tuning some of its text models.

### 11.6 Microsoft

Microsoft's Azure OpenAI service follows the OpenAI split. Its babbage-002 and davinci-002 models are fine-tuned with prompt completion data and its chat models with the messages format.

### 11.7 Production architecture

A typical production system turns a labelled table into prompt completion JSONL with a fixed pattern. It fine-tunes a small model with completion only loss and scores it with exact match on a held out split.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a prompt completion dataset of at least 50 examples for classifying support tickets into four categories and tokenize it with completion only labels.

### 12.2 Step-by-step implementation

1. Write or collect ticket texts and their correct category in a CSV file.
2. Turn each row into a prompt with a fixed separator and a completion with a leading space.
3. Tokenize each example and mask the prompt tokens with -100 as in section 7.
4. Decode two examples and confirm only the label and end token are trained.
5. Save the dataset as JSONL and keep 10 percent aside as a test split.

### 12.3 Production-ready approach

A production ready approach builds the prompt from one shared function used at both training and inference. It keeps the separator and end token fixed and scores every new model on a held out split.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is inconsistent prompt phrasing or separators across examples. Others are a missing end of sequence token and a missing leading space so the model learns an unusual token split.

### 13.2 Debugging techniques

When a fine-tuned model struggles check that the production prompt uses exactly the same pattern and separator as training. Then decode a training example to confirm the masking.

### 13.3 Monitoring

Track completion accuracy across different prompt styles revealing where the model may need more training coverage.

### 13.4 Logging

Log prompt and completion pairs alongside their source for later review and quality checks.

### 13.5 Security

Review prompts and completions for sensitive information before they enter the training dataset.

### 13.6 Cost optimization

The prompt completion format uses fewer tokens than a full chat template because it has no role markers or system message. Short one token labels also make inference very cheap.

---

## 14. Summary

### 14.1 Key takeaways

- The prompt completion format pairs an input prompt with the completion that should follow it.
- It suits single exchange tasks without conversation history.
- A fixed separator and an end token and completion only loss make it work well.

### 14.2 Important points to remember

- Use this format only for genuinely single-exchange tasks.
- Keep prompt and completion styling fully consistent across the dataset.
- The next lesson covers the JSONL format the file structure most fine-tuning data actually uses.

### 14.3 Quick revision

The prompt completion format pairs a simple prompt with its expected completion well suited to genuinely single-exchange tasks. The next lesson covers the JSONL format the file structure most fine-tuning data actually uses.

