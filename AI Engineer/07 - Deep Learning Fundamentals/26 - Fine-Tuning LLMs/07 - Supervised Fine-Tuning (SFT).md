# Supervised Fine-Tuning (SFT)

*AI Engineer › Deep Learning Fundamentals › Fine-Tuning LLMs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/supervised-fine-tuning-sft

The previous lesson covered instruction tuning which teaches a model to follow requests. This lesson looks at the training method underneath it. Supervised fine-tuning or SFT is the general recipe of training on input and target output pairs. Here we open it up: the exact loss what gets masked which hyperparameters matter and where SFT stops working so that RLHF and DPO are needed.

![Labeled input output example pairs used to fine-tune a model teaching it the desired behavior directly](../images/supervised-fine-tuning-sft/1785844189322-517821451.png)

*This is exactly what supervised fine-tuning does: it teaches a model desired behavior directly from labeled examples.*

---

## 1. Introduction

### 1.1 What is it?

Supervised fine-tuning trains a pretrained model on labelled examples where each example is an input plus the exact output we want. For language models the output is a sequence of tokens and the model is trained with teacher forcing. At every position it sees the correct previous tokens and is pushed to give high probability to the correct next token of the target.

### 1.2 Why does it exist?

Pretraining gives a model knowledge but not a job. SFT is the most direct way to give it one. If you can write down what a good answer looks like you can train the model to imitate it. It is stable cheap compared with reinforcement learning and needs only standard tools.

### 1.3 Why should you learn it?

SFT is the first post training stage of almost every open and closed chat model and it is also what you will run most often as an AI engineer. Customising a model to a support tone a JSON output format or a domain such as GST invoices is usually an SFT job. Instruction tuning from the previous lesson is SFT applied to instruction data.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A student learns to solve math problems by studying many worked examples each showing a problem alongside its correct solution. Supervised fine-tuning trains a model the same way using labeled examples of correct input and output pairs.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A fintech team wants a model that reads a bank SMS and returns the amount merchant and date as clean JSON. Prompting gets the format right most of the time but not always. A few thousand labelled SMS and JSON pairs used for SFT make the format reliable and cut the prompt to a single line.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Prompting cannot change the model's weights so long instructions and examples must be sent on every call and behaviour can still drift. SFT moves the desired behaviour into the weights. Later methods like RLHF need an SFT model as their starting point because they only refine behaviour the model can already produce.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Supervised fine-tuning | Training a pretrained model on input and target output pairs with a supervised loss |
| Labelled example | One training pair such as a prompt and its ideal completion or a full chat conversation |
| Teacher forcing | Feeding the correct previous target tokens during training instead of the model's own guesses |
| Cross entropy loss | The negative log probability of each correct target token averaged over the trained positions |
| Completion only loss | Computing the loss only on the answer tokens by labelling prompt tokens as -100 |
| Packing | Joining several short examples into one long sequence to avoid wasting compute on padding |

### 3.2 Fundamental principles

For a prompt x and a target answer y with tokens y1 to yT the SFT loss is the average of -log p(yt | x, y1 ... yt-1) over the answer tokens. Lower loss means the model puts more probability on the exact target. The model is shown one ideal answer per prompt so SFT is imitation learning. It learns to copy the demonstrations including any mistakes in them.

![A labeled example pairing input and correct output the model training to match this correct output and this repeating across many labeled examples](../images/supervised-fine-tuning-sft/1785776331041-545018296.png)

*This repeated matching process across many examples is exactly what supervised fine-tuning does at scale.*

### 3.3 Important components

- A pretrained or instruction tuned starting checkpoint.
- A labelled dataset in prompt and completion form or chat messages form.
- Tokenisation with labels set to -100 on prompt and padding positions.
- The cross entropy loss and an optimiser such as AdamW with a small learning rate.
- A held out validation set to catch overfitting.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Collect and clean labelled pairs. Remove duplicates and wrong answers.
> - Format each pair with the chat template the model will use at inference.
> - Tokenise and mask prompt tokens in the labels.
> - Train for one to three epochs. Typical learning rates are around 1e-5 to 2e-5 for full fine-tuning and around 1e-4 to 2e-4 for LoRA.
> - Evaluate on held out prompts and keep the checkpoint with the best validation result.

### 4.2 Internal processing

Internally SFT is ordinary backpropagation. The model runs one forward pass over the whole sequence. Because of the causal mask each position only sees earlier tokens so one pass gives a prediction for every next token at once. The logits are shifted by one position against the labels and cross entropy is computed with ignore_index=-100 so masked positions contribute nothing. Section 7.1 computes this by hand and shows it equals the loss Hugging Face returns.

### 4.3 Data flow

Raw pairs become templated text then token ids with matching labels. Batches go through the model which outputs logits for every position. The masked loss is backpropagated and the optimiser updates either all weights or only LoRA adapters. Checkpoints are evaluated and the best one moves on to preference tuning or straight to deployment.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Pretraining covered earlier builds broad general knowledge. Supervised fine-tuning trains on labeled input-output pairs. RLHF covered later further refines the model using human feedback.

![Pretraining building broad general knowledge supervised fine-tuning training on labeled input-output pairs and RLHF further refining the model using human feedback](../images/supervised-fine-tuning-sft/1785776332432-954345321.png)

*This full pipeline from pretraining through supervised fine-tuning to RLHF is exactly how many modern assistant models get built.*

### 5.2 Component interaction

- SFT is the general method and instruction tuning from the previous lesson is SFT on instruction data.
- It can update all weights or only adapters from LoRA and QLoRA earlier in this module.
- RLHF in the next lesson starts from an SFT model and uses it as the reference policy.
- DPO later in this module also starts from an SFT model.

### 5.3 Scalability considerations

SFT cost grows with the number of tokens trained not just the number of examples. Packing short examples and using LoRA keeps runs cheap. Data quality is the real bottleneck. Human written demonstrations are expensive so teams often generate candidate answers with a strong model and keep only those that pass checks. This is called rejection sampling or distillation.

### 5.4 Where it fits in production

In production SFT is usually the first post training step after pretraining and often the only one for focused business tasks. A team might run SFT with LoRA every few weeks as new labelled data arrives and ship the adapter behind the same base model.

---

## 6. Examples

### 6.1 Beginner example

Take the pair: prompt "Question: How many days are in a leap year? Answer:" and target " 366." The prompt tokens get label -100. The target tokens and the end of sequence token get their real ids. During training the model is pushed to predict " 366" after the prompt then "." then the end token. Nothing else is trained.

### 6.2 Intermediate example

Build an SFT set from real support chats. Export chats that customers rated highly. Remove names phone numbers and order ids. Keep only the final agent answer as the target and the conversation so far as the prompt. Then train with completion only loss. This turns past good behaviour into training data without writing anything new by hand.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> OpenAI's InstructGPT paper describes the first stage of training as SFT on about 13,000 prompts with answers written by labellers. The SFT model was then improved with RLHF. Meta's Llama 2 paper reports that a smaller set of about 27,500 high quality SFT annotations worked better than millions of lower quality third party examples.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable SFT example. It masks the prompt computes the SFT loss by hand to show what Hugging Face does inside and then trains GPT-2 on three labelled pairs with a plain PyTorch loop.

```python
import torch
import torch.nn.functional as F
from transformers import AutoModelForCausalLM, AutoTokenizer

torch.manual_seed(0)
tokenizer = AutoTokenizer.from_pretrained("gpt2")
model = AutoModelForCausalLM.from_pretrained("gpt2")

labeled_dataset = [
    ("Question: What is the capital of India?\nAnswer:", " New Delhi."),
    ("Question: How many days are in a leap year?\nAnswer:", " 366."),
    ("Question: Which gas do plants absorb?\nAnswer:", " Carbon dioxide."),
]

def encode(prompt, answer):
    p = tokenizer(prompt)["input_ids"]
    a = tokenizer(answer + tokenizer.eos_token)["input_ids"]
    input_ids = torch.tensor([p + a])
    labels = torch.tensor([[-100] * len(p) + a])
    return input_ids, labels

input_ids, labels = encode(*labeled_dataset[0])
logits = model(input_ids).logits
shift_logits = logits[:, :-1, :]
shift_labels = labels[:, 1:]
manual = F.cross_entropy(shift_logits.reshape(-1, shift_logits.size(-1)), shift_labels.reshape(-1), ignore_index=-100)
builtin = model(input_ids, labels=labels).loss
print(f"answer tokens trained: {(labels != -100).sum().item()}")
print(f"manual loss {manual.item():.4f} | model loss {builtin.item():.4f}")

optimizer = torch.optim.AdamW(model.parameters(), lr=5e-5)
model.train()
for epoch in range(5):
    total = 0.0
    for prompt, answer in labeled_dataset:
        input_ids, labels = encode(prompt, answer)
        loss = model(input_ids, labels=labels).loss
        loss.backward()
        optimizer.step()
        optimizer.zero_grad()
        total += loss.item()
    print(f"epoch {epoch} mean loss {total / len(labeled_dataset):.3f}")
```

Output on CPU:

```text
answer tokens trained: 4
manual loss 3.2477 | model loss 3.2477
epoch 0 mean loss 3.641
epoch 1 mean loss 1.647
epoch 2 mean loss 0.787
epoch 3 mean loss 0.352
epoch 4 mean loss 0.181
```

The manual and built in losses match which confirms that the model shifts labels by one position and ignores -100. The loss falls quickly because three examples are easy to memorise. On real data you would watch a validation set to stop before that happens.

### 7.2 Code explanation

- encode joins prompt and answer ids and builds labels with -100 on every prompt token so only the answer is trained.
- The answer ends with the end of sequence token so the model learns where to stop.
- logits[:, :-1] and labels[:, 1:] line up each position with the next token. This shift is what the model does internally when you pass labels.
- F.cross_entropy with ignore_index=-100 skips the masked prompt positions.
- The loop is the whole of SFT. Trainer and TRL's SFTTrainer wrap the same steps with batching logging and checkpointing.

### 7.3 Best coding practices

- Use a small learning rate and one to three epochs. Many epochs on a small set cause memorisation.
- Train on completions only unless the prompts themselves are worth learning.
- Keep the same chat template for training and inference.
- Hold out a validation set and save the best checkpoint not just the last one.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers for models tokenizers and the Trainer.
- Hugging Face TRL whose SFTTrainer takes prompt and completion or chat message datasets and handles templates packing and completion only loss.
- Hugging Face PEFT for running SFT with LoRA or QLoRA adapters.

### 8.2 Frameworks

Higher level tools such as Axolotl LLaMA-Factory and Unsloth run SFT from a config file. Managed services such as the OpenAI fine-tuning API also offer supervised fine-tuning on uploaded chat examples for some of their models.

### 8.3 Tools

Labelling tools such as Label Studio and Argilla help teams write and review demonstrations. Experiment trackers such as Weights and Biases or MLflow record losses and settings for each run.

### 8.4 When to use each

Use SFT when you can write good target answers. Use RLHF or DPO from the next lessons when it is easier to say which of two answers is better than to write the perfect answer yourself.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Simple and stable. It is the same loss as pretraining.
- Needs only labelled pairs and standard tools.
- Very effective for format tone and domain behaviour.
- Works with LoRA so it can run on a single GPU.

### 9.2 Drawbacks

- Good demonstrations are expensive to write and review.
- The model imitates the data including its errors and style quirks.
- It only sees one good answer per prompt so it never learns which bad answers to avoid.
- Training too long can cause catastrophic forgetting of general skills.

### 9.3 Trade-offs

SFT is cheap and reliable but limited by its data. It teaches what to say not what to avoid. That gap is why preference methods like RLHF and DPO usually follow SFT for chat models.

### 9.4 Common mistakes

- Training on prompt tokens by accident so the model learns to generate questions.
- Too many epochs on a tiny dataset which leads to memorisation.
- A different chat template at inference than in training.
- Not checking general benchmarks after SFT and missing a drop in general ability.

---

## 10. Best Practices

### 10.1 Industry standards

Modern post training pipelines start with SFT then add preference tuning. Model reports from Meta and others describe several rounds of SFT data collection with careful quality filtering.

### 10.2 Optimization techniques

Favour quality over quantity. Deduplicate filter wrong or unsafe answers and balance task types. Pack short examples and use LoRA or QLoRA to cut memory.

### 10.3 Performance recommendations

Evaluate on a held out task set and on general benchmarks after every run. Compare against the starting model so you can see both the gain on your task and any loss elsewhere.

---

## 11. Real Company Usage

### 11.1 OpenAI

The InstructGPT paper in 2022 describes SFT on labeller written demonstrations as the first of three stages before reward modelling and RLHF. OpenAI's public fine-tuning API also offers supervised fine-tuning for customers.

### 11.2 Meta

The Llama 2 paper describes SFT followed by RLHF for Llama 2-Chat and reports that fewer high quality SFT examples beat a much larger lower quality set.

### 11.3 Google

Google's Flan-T5 and Flan-PaLM models were trained with large scale SFT on instruction data and Google Cloud Vertex AI offers supervised tuning for Gemini models.

### 11.4 Hugging Face

Hugging Face maintains TRL whose SFTTrainer is one of the most used open source tools for SFT and published Zephyr which was trained with SFT followed by DPO.

### 11.5 Production architecture

A common setup keeps a shared base model and trains one LoRA adapter per use case with SFT. A registry tracks each adapter's dataset version and evaluation scores and the serving layer loads the right adapter per request.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Fine-tune a small model to turn Indian bank SMS messages into JSON with amount merchant date and type.

### 12.2 Step-by-step implementation

1. Write or collect 300 to 1,000 SMS messages with the correct JSON as the target.
2. Format each as a chat with the SMS in the user turn and the JSON in the assistant turn.
3. Run SFT with LoRA on a small model and mask the user turn.
4. Measure exact match and JSON validity on 100 held out messages and compare with the base model using a prompt.

### 12.3 Production-ready approach

For production add schema validation of every output keep a fallback to a prompted model for low confidence cases and retrain when new SMS formats appear.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Typical bugs are unmasked prompts a missing end of sequence token padding tokens that are not masked and a tokenizer without a pad token which crashes batching. Another is a learning rate fit for LoRA used for full fine-tuning which destroys the model.

### 13.2 Debugging techniques

Decode a training batch and print tokens with their labels. Overfit ten examples to near zero loss to prove the pipeline works. If validation loss rises while training loss falls stop earlier or add data.

### 13.3 Monitoring

Track training loss validation loss and a few fixed sample generations at each checkpoint. Sample generations catch problems such as repetition that loss alone misses.

### 13.4 Logging

Log the dataset version chat template base model revision learning rate epochs and LoRA settings for every run.

### 13.5 Security

Remove personal data from training examples since a fine-tuned model can repeat memorised text. Review examples for harmful content and re-run safety evaluations after SFT because fine-tuning can weaken safety behaviour.

### 13.6 Cost optimization

Use LoRA or QLoRA pack sequences and start with a small model to test data quality before paying for a large run.

---

## 14. Summary

### 14.1 Key takeaways

- SFT trains on input and target pairs with teacher forcing and cross entropy.
- The loss is usually computed only on the answer tokens using -100 labels.
- It teaches what to say but not what to avoid.

### 14.2 Important points to remember

- One to three epochs and a small learning rate are typical.
- SFT is the starting point for RLHF and DPO.
- The next lesson covers RLHF which improves an SFT model using human preferences.

### 14.3 Quick revision

Supervised fine-tuning trains a model to imitate labelled answers using masked cross entropy and teacher forcing. It is the base of instruction tuning and the first post training stage for chat models. The next lesson covers RLHF which uses human preference comparisons to improve on what SFT alone can teach.

