# What is SFT?

*AI Engineer › Fine-Tuning › Supervised Fine-Tuning (SFT)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/what-is-sft

The previous module prepared fine-tuning data through instruction datasets conversations chat templates tokenization packing and shuffling. This module uses that data to actually train a model. The first topic is supervised fine-tuning or SFT which trains a pretrained model on example inputs paired with the exact outputs you want.

![Labeled input output examples with a model trained directly on these pairs learning the desired behavior explicitly](../images/what-is-sft/1785861281996-616420357.png)

*This is exactly what supervised fine-tuning is: training a model directly on clear labeled examples of the behavior it should learn.*

---

## 1. Introduction

### 1.1 What is it?

Supervised fine-tuning or SFT is continued training of a pretrained language model on a dataset of input and target output pairs. Each pair shows the model a prompt and the response it should give. The word supervised means every example comes with the correct answer written by a person or a stronger model.

Under the hood SFT uses the same objective as pretraining: predict the next token. The difference is the data and the loss. The data is a curated set of prompts and good responses rather than raw web text. The loss is usually computed only on the response tokens so the model learns to answer and not to repeat the question.

### 1.2 Why does it exist?

A base model trained only on web text is a document completer. Ask it a question and it may continue with more questions or ramble in the style of a forum page. SFT exists to turn that raw ability into a specific behaviour: follow instructions and answer in a fixed format or use a company's tone or solve one task well. It is the cheapest and most direct way to show a model what good output looks like.

### 1.3 Why should you learn it?

Almost every assistant model you use went through SFT. InstructGPT and Llama 2 Chat both started their post training with an SFT stage. Fine-tuning APIs from OpenAI Google Amazon and Microsoft offer supervised fine-tuning as their default method. Every later topic in this course such as PEFT LoRA and preference tuning builds on top of an SFT run so you need to understand exactly what happens in one.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A new hire at a bank call centre already speaks good English. That is pretraining. On day one the trainer sits with them and plays recorded calls: here is what the customer said and here is exactly what a good agent replied. After a few hundred such examples the new hire answers in the bank's style. SFT gives a pretrained model the same kind of worked examples.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A fintech company wants an assistant that answers UPI dispute questions in three short steps and always ends with the support ticket link. Prompting a base model gives long and inconsistent replies. With a few thousand written examples of ideal answers SFT trains the model to produce that format reliably and with a much shorter prompt.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The previous module produced clean labelled examples in the right template. Data alone does nothing. SFT is the training step that turns those examples into a model whose weights have actually changed. It is also the first stage before preference methods like RLHF and DPO.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Base model | A pretrained model that only continues text and has not been taught to follow instructions |
| SFT dataset | Prompt and response pairs or full conversations written to show the desired behaviour |
| Next token prediction | The training objective. At each position the model predicts the following token |
| Cross entropy loss | How wrong the predicted token probabilities are. Training lowers it |
| Teacher forcing | During training the model always sees the true previous tokens not its own guesses |
| Loss masking | Setting prompt token labels to -100 so only response tokens count in the loss |
| Overfitting | When the model memorises training answers and does worse on new prompts |

### 3.2 Fundamental principles

Pretraining learns from trillions of raw tokens with no notion of a correct answer. SFT learns from a much smaller set of curated examples. Often a few thousand to a few hundred thousand. It keeps the same next token loss but applies it only where a correct target exists. Quality matters more than quantity here. The LIMA paper from Meta showed that about 1,000 carefully chosen examples could already produce a strong instruction follower from a good base model.

![Unsupervised pretraining learning from raw text alone compared with supervised fine-tuning learning from explicit correct examples](../images/what-is-sft/1785861283890-975816193.png)

*This comparison is exactly why SFT matters: it gives a model explicit correct examples of exactly what it should learn to do.*

### 3.3 Important components

- The pretrained base model whose weights will be updated.
- The SFT dataset of prompts and target responses formatted with the model's chat template.
- The tokenizer and collator that turn text into input_ids and labels with prompt tokens masked.
- The optimiser and hyperparameters: learning rate and epochs and batch size. SFT uses a small learning rate so the model keeps its general knowledge.
- The evaluation set of held out prompts used to check that the model generalises and does not just memorise.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Start with a pretrained base model and its tokenizer.
> - Format each example with the chat template and tokenize it.
> - Build labels: copy the token IDs and set every prompt token to -100.
> - Run the model on the full sequence. Compute cross entropy between its predictions and the labels.
> - Backpropagate and update the weights with a small learning rate.
> - Repeat for one to three epochs and check validation loss and sample outputs on held out prompts.

### 4.2 Internal processing

For one example the model reads prompt plus response in a single forward pass. Because of the causal attention mask every position can only see the tokens before it. At each position the model outputs a probability for every token in the vocabulary. The loss compares the probability given to the true next token with the target. Prompt positions are skipped because their labels are -100. The gradient of the remaining loss tells each weight how to change so the correct response becomes more likely next time.

![A pretrained model trained on labeled examples of desired behavior producing a supervised fine-tuned model](../images/what-is-sft/1785861285484-397805692.png)

*This flow is exactly the standard SFT pattern using explicit labeled examples to shape a pretrained model's behavior directly.*

### 4.3 Data flow

SFT commonly uses the instruction and conversation and question answer datasets covered in the previous module. Whatever the source the data reaches the model in the same shape: token IDs plus labels with prompt or user turns masked out. A single consistent chat template across training and inference is essential. A mismatch is one of the most common reasons an SFT model behaves oddly in production.

![SFT commonly using instruction datasets conversation datasets and question answer datasets](../images/what-is-sft/1785861287143-24964524.png)

*These are exactly the dataset formats from the previous module that SFT actually trains on in practice.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A base model goes through supervised fine-tuning using a labeled dataset producing an SFT model ready for further alignment or deployment.

![A base model going through supervised fine-tuning using a labeled dataset producing an SFT model ready for further alignment or deployment](../images/what-is-sft/1785861288726-904370608.png)

*This end-to-end view is exactly how SFT fits within the broader fine-tuning lifecycle covered throughout this course.*

### 5.2 Component interaction

- The next lesson covers chat fine-tuning which applies SFT to multi turn conversations and teaches the model to speak only in the assistant role.
- This connects to the instruction dataset. Conversation dataset and chat templates lessons in the previous module which produce the data SFT trains on.
- It connects to the PEFT module that follows this one. LoRA and other PEFT methods change which weights SFT updates but not the SFT objective itself.
- It also connects to preference tuning such as RLHF and DPO later in the course which usually starts from an SFT model.

### 5.3 Scalability considerations

SFT cost grows with the number of training tokens times the model size. Full fine-tuning of a 7B model needs several large GPUs because the optimiser keeps extra state for every weight. That is why most teams pair SFT with PEFT methods such as LoRA. On data more is not always better. A few thousand clean and diverse examples often beat a hundred thousand noisy ones.

### 5.4 Where it fits in production

In production SFT is the first post training stage. A team trains an SFT model and evaluates it. Then they either deploy it directly or use it as the starting point for preference tuning. The SFT checkpoint is versioned together with the exact dataset and chat template so it can be reproduced.

---

## 6. Examples

### 6.1 Beginner example

This shows what the model actually learns from one question and answer pair. Each position predicts the next token. Only predictions that produce the answer are counted in the loss.

```python
prompt = ["Q:", "Capital", "of", "India?", "A:"]
response = ["New", "Delhi", "<eos>"]

tokens = prompt + response
labels = ["-100"] * len(prompt) + response

print(f"{'position':<9}{'input':<10}{'predicts':<10}{'in loss'}")
for i in range(len(tokens) - 1):
    target = labels[i + 1]
    print(f"{i:<9}{tokens[i]:<10}{tokens[i + 1]:<10}{'no' if target == '-100' else 'yes'}")

# Output:
# position input     predicts  in loss
# 0        Q:        Capital   no
# 1        Capital   of        no
# 2        of        India?    no
# 3        India?    A:        no
# 4        A:        New       yes
# 5        New       Delhi     yes
# 6        Delhi     <eos>     yes
```

### 6.2 Intermediate example

A team fine-tunes an open model on 20,000 instruction examples that cover summarisation and classification and extraction and translation. Every example uses the same chat template. They hold out 1,000 examples. After two epochs the validation loss stops improving so they stop there. Manual review of 100 outputs shows the model follows the requested format in nearly all cases. That set of checks is a typical first SFT project.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A support team collects 6,000 past tickets where senior agents wrote excellent replies. They remove personal data and format each ticket as a user and assistant conversation and run SFT with LoRA on a 7B open model. The result answers in the company tone with the right policy links and needs a far shorter system prompt than the base model did.

---

## 7. Code Implementation

### 7.1 Complete implementation

The script below runs a real SFT loop on a tiny GPT-2 style model built from scratch so nothing is downloaded. It masks the prompt tokens with -100 and trains on three question and answer pairs and then generates an answer. Real SFT uses a pretrained model and far more data but the mechanics are exactly the same.

```python
import torch
from transformers import GPT2Config, GPT2LMHeadModel
from transformers.utils import logging

logging.set_verbosity_error()

torch.manual_seed(0)

pairs = [
    ("Refund time? ", "7 days."),
    ("Reset password? ", "Use the link."),
    ("Track order? ", "See My Orders."),
]

chars = sorted({c for p, r in pairs for c in p + r})
stoi = {c: i + 1 for i, c in enumerate(chars)}
EOS = len(stoi) + 1


def encode(prompt, response):
    p = [stoi[c] for c in prompt]
    r = [stoi[c] for c in response] + [EOS]
    input_ids = p + r
    labels = [-100] * len(p) + r
    return input_ids, labels


def make_batch(pairs):
    rows = [encode(p, r) for p, r in pairs]
    width = max(len(ids) for ids, _ in rows)
    ids = [x + [0] * (width - len(x)) for x, _ in rows]
    labels = [y + [-100] * (width - len(y)) for _, y in rows]
    mask = [[1] * len(x) + [0] * (width - len(x)) for x, _ in rows]
    return torch.tensor(ids), torch.tensor(labels), torch.tensor(mask)


config = GPT2Config(
    vocab_size=EOS + 1, n_positions=64, n_embd=64, n_layer=2, n_head=2,
    bos_token_id=EOS, eos_token_id=EOS, pad_token_id=0,
)
model = GPT2LMHeadModel(config)
optimizer = torch.optim.AdamW(model.parameters(), lr=3e-3)

input_ids, labels, attention_mask = make_batch(pairs)
print("Tokens in batch:", int(attention_mask.sum()), "| tokens with loss:", int((labels != -100).sum()))

for step in range(1, 201):
    out = model(input_ids=input_ids, attention_mask=attention_mask, labels=labels)
    out.loss.backward()
    optimizer.step()
    optimizer.zero_grad()
    if step in (1, 50, 200):
        print(f"step {step:3d} loss {out.loss.item():.3f}")

itos = {i: c for c, i in stoi.items()}
model.eval()
prompt = "Refund time? "
ids = torch.tensor([[stoi[c] for c in prompt]])
with torch.no_grad():
    for _ in range(10):
        next_id = model(input_ids=ids).logits[0, -1].argmax().item()
        if next_id == EOS:
            break
        ids = torch.cat([ids, torch.tensor([[next_id]])], dim=1)
print("Answer:", "".join(itos[i] for i in ids[0, len(prompt):].tolist()))

# Output:
# Tokens in batch: 79 | tokens with loss: 37
# step   1 loss 3.416
# step  50 loss 0.063
# step 200 loss 0.005
# Answer: 7 days.
```

### 7.2 Code explanation

- encode joins prompt and response and builds labels where prompt positions are -100. Only 37 of the 79 real tokens in the batch count in the loss.
- make_batch pads every row to the same width. Padding gets attention mask 0 and label -100 so it is ignored.
- Passing labels to GPT2LMHeadModel makes it shift the labels by one position and compute next token cross entropy for you.
- The loss falls from 3.416 to 0.005 because the model has memorised three short answers. On real data you would watch validation loss to avoid exactly this kind of memorisation.
- Greedy generation stops at the end of sequence token. Teaching the model to emit that token is why every response ends with EOS.

### 7.3 Best coding practices

- Mask prompt and padding tokens with -100 so the model learns to answer and not to copy questions.
- Use the model's own chat template for training and inference.
- Use a small learning rate. Around 1e-5 to 2e-5 for full fine-tuning or around 1e-4 to 2e-4 for LoRA is a common starting point.
- Train for few epochs and keep a held out set. Stop when validation loss stops falling.
- Read sample generations after every run. Loss alone does not show format or tone problems.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers for models and tokenizers and the Trainer class.
- TRL from Hugging Face with SFTTrainer and SFTConfig built for supervised fine-tuning of language models.
- PEFT from Hugging Face for LoRA and other parameter efficient methods used with SFT.
- Axolotl and LLaMA-Factory and Unsloth which wrap these libraries with config files and speed ups.

### 8.2 Frameworks

TRL SFTTrainer is the usual starting point. For a dataset with prompt and completion columns it computes the loss only on the completion by default. The snippet below needs a GPU and downloads a 0.5B model so treat it as a template.

```python
from datasets import Dataset
from trl import SFTConfig, SFTTrainer

train = Dataset.from_list([
    {"prompt": "Summarise: The order was delayed by rain.", "completion": " Delay due to rain."},
    {"prompt": "Translate to Hindi: Thank you", "completion": " Dhanyavaad"},
])

config = SFTConfig(output_dir="sft-out", num_train_epochs=3, learning_rate=2e-5)
trainer = SFTTrainer(model="Qwen/Qwen2.5-0.5B", args=config, train_dataset=train)
trainer.train()
```

### 8.3 Tools

Evaluation tools such as lm-evaluation-harness run standard benchmarks on the SFT model. For your own task a small set of held out prompts with reference answers plus human or LLM judge review is usually more useful. Experiment trackers such as Weights and Biases or MLflow store loss curves and configs.

### 8.4 When to use each

Use TRL directly when you want control in Python. Use Axolotl or LLaMA-Factory when you prefer YAML configs and many ready recipes. Use Unsloth when GPU memory is tight. Use a managed fine-tuning API when you want SFT on a closed model without running GPUs yourself.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- It directly teaches the exact behaviour and format you want using examples you can read and audit.
- It is simple: the same next token loss as pretraining on a much smaller dataset.
- It is well supported by every major library and fine-tuning API.
- A good SFT model is the standard starting point for preference tuning.

### 9.2 Drawbacks

- The model can only be as good as its examples. Errors and inconsistent styles in the data are learned too.
- It teaches the model to imitate one answer per prompt. It does not learn which of two answers people prefer.
- Training on new facts with SFT can increase hallucination because the model learns to answer confidently about things it does not really know.
- Too many epochs or a high learning rate cause overfitting and loss of general skills.

### 9.3 Trade-offs

SFT trades nuance for simplicity. It is direct and reliable for teaching format and style and task behaviour. Preference methods are better at subtle qualities such as helpfulness and safety but need an SFT model first and cost more to run.

### 9.4 Common mistakes

- Computing loss on the prompt as well as the response so the model learns to echo questions.
- Training with one chat template and serving with another.
- Using a narrow dataset so the model fails on slightly different prompts.
- Training for many epochs on a small dataset and memorising answers.
- Judging success only by training loss and never reading generated outputs.

---

## 10. Best Practices

### 10.1 Industry standards

The common recipe is SFT first with a curated dataset and a held out evaluation set. Then optionally preference tuning. Most teams use LoRA or QLoRA for SFT on open models unless they have the hardware for full fine-tuning.

### 10.2 Optimization techniques

Spend effort on data before hyperparameters. Remove duplicates and contradictory answers. Cover the full range of real prompts. Then tune learning rate and epochs using validation loss.

### 10.3 Performance recommendations

Evaluate on held out prompts that were never in training. Compare against the base model with a good prompt so you can prove SFT actually helped.

---

## 11. Real Company Usage

### 11.1 OpenAI

The InstructGPT paper from OpenAI in 2022 trained GPT-3 with SFT on human written demonstrations before RLHF. OpenAI's fine-tuning API today offers supervised fine-tuning as its default method alongside DPO and reinforcement fine-tuning.

### 11.2 Google

Google Cloud Vertex AI offers supervised fine-tuning for Gemini models where you upload prompt and response examples in JSONL.

### 11.3 Meta

The Llama 2 paper describes SFT on high quality instruction data as the first stage of building Llama 2 Chat before RLHF. Meta's LIMA paper studied how far SFT on only about 1,000 examples can go.

### 11.4 Hugging Face

Hugging Face maintains TRL whose SFTTrainer is one of the most widely used open source tools for SFT. Its Zephyr models were built with SFT followed by DPO.

### 11.5 Amazon

Amazon Bedrock supports fine-tuning of selected models such as Amazon Nova on labelled prompt and completion data. This is supervised fine-tuning as a managed service.

### 11.6 Microsoft

Microsoft Azure AI Foundry offers supervised fine-tuning for Azure OpenAI models and several open models with training data uploaded as JSONL conversations.

### 11.7 Production architecture

A typical production setup stores the SFT dataset with a version and runs SFT with LoRA through a training script or managed API. It evaluates on held out prompts and registers the checkpoint and only then deploys it or passes it to preference tuning.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a tiny SFT experiment that shows loss masking and overfitting in action using the code in section 7.

### 12.2 Step-by-step implementation

1. Run the script from section 7 and note the final loss and answer.
2. Remove the -100 masking so labels equal input_ids. Compare the loss and see that the model now also learns to predict question text.
3. Add five new pairs and hold out two of them. Track loss on the held out pairs every 25 steps.
4. Increase the steps until held out loss starts rising. That point is where overfitting begins.
5. Repeat the same idea with TRL SFTTrainer and a small open model if you have access to a GPU.

### 12.3 Production-ready approach

A production ready approach uses a curated and deduplicated dataset in the model's chat template. It runs LoRA on an open model or uses a managed SFT API. It keeps a held out evaluation set with task specific metrics and logs configs so every checkpoint can be reproduced.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

One common bug is a missing end of sequence token so the model never stops talking. Another is labels that are not masked so the model echoes prompts. Others are a chat template mismatch between training and serving and padding tokens counted in the loss.

### 13.2 Debugging techniques

Decode a few batches back to text and print which tokens have real labels. This catches most masking and template bugs in minutes. If training loss falls but validation loss rises early reduce epochs or learning rate. If outputs are fine in training but odd in production compare the exact prompt strings used in both.

### 13.3 Monitoring

Track training loss and validation loss together. Track task metrics on a fixed set of held out prompts after each epoch. A widening gap between training and validation loss is the first sign of overfitting.

### 13.4 Logging

Log the dataset version and chat template and base model revision. Log the learning rate and epochs and seed and the final checkpoint path for every SFT run.

### 13.5 Security

SFT data often comes from real customer chats. Remove names and phone numbers and account numbers and other personal data before training because the model can memorise and repeat them.

### 13.6 Cost optimization

SFT is far cheaper than pretraining. LoRA or QLoRA cut GPU memory further. A smaller clean dataset trained for fewer epochs is often both cheaper and better than a large noisy one.

---

## 14. Summary

### 14.1 Key takeaways

- Supervised fine-tuning trains a pretrained model on prompt and response pairs with the next token loss.
- Loss is computed only on response tokens by setting prompt labels to -100.
- It is the standard first post training stage before preference tuning.
- Data quality and consistent chat templates matter more than dataset size.

### 14.2 Important points to remember

- Use a small learning rate and few epochs and watch validation loss.
- Always read sample outputs and evaluate on held out prompts.
- Teach the model to end with the end of sequence token.
- The next lesson covers chat fine-tuning which applies SFT to multi turn conversations.

### 14.3 Quick revision

Supervised fine-tuning trains a pretrained model on labelled prompt and response examples using next token prediction with the prompt masked out. It is the standard first stage of post training and its quality depends mainly on the data. The next lesson covers chat fine-tuning which applies SFT to multi turn conversations.

