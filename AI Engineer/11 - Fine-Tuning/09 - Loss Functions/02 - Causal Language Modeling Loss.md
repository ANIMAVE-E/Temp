# Causal Language Modeling Loss

*AI Engineer › Fine-Tuning › Loss Functions* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/causal-language-modeling-loss

The previous lesson covered cross entropy loss, the general way to measure prediction error. This lesson covers causal language modeling loss, which applies that same idea to every position of a text sequence to train a model to predict the next token.

![A text sequence so far with the model predicting the next token cross-entropy loss applied to that prediction](../images/causal-language-modeling-loss/1785864248740-850085571.png)

*This is exactly what causal language modeling loss does: it applies cross-entropy loss to next-token prediction one position at a time through a whole sequence.*

---

## 1. Introduction

### 1.1 What is it?

Causal language modeling (CLM) loss is the average cross entropy of predicting token t+1 from tokens 1 to t, computed at every position of a sequence at once. A causal attention mask makes sure each position can only look at earlier tokens, so the model never sees the answer it is asked to predict.

### 1.2 Why does it exist?

It matches how decoder models such as GPT, Llama, Gemma and Qwen generate text at inference time: one token at a time, each conditioned only on what came before. Training on the same task the model will perform means no mismatch between training and use. It also needs no human labels, because the next token in any text is its own label.

### 1.3 Why should you learn it?

This is the loss behind pretraining and behind most supervised fine-tuning of LLMs. When you fine-tune a chat model, the loss you watch is CLM loss, and decisions such as masking the prompt, handling padding and packing sequences all change what that number means.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Guessing the next word in a sentence while reading it left to right without peeking ahead mirrors exactly how causal language modeling loss trains a model.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team in Hyderabad fine-tunes an open model on 20,000 support conversations. Their first run trains on the full text including the customer's questions, so part of the loss is spent teaching the model to write customer questions. Masking the prompt so that only the agent's replies count makes the model better at the part it will actually do.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Cross-entropy loss covered in the previous lesson provides the general mechanism. Causal language modeling loss applies it specifically to the next-token prediction task most modern language models are trained on.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Causal mask | An attention mask that blocks each position from attending to later positions |
| Next token prediction | Predicting the token right after a given prefix |
| Autoregressive model | A model that generates one token at a time and feeds each output back in |
| Teacher forcing | During training the model sees the true previous tokens, not its own earlier predictions |
| Label shift | The label for position t is the input token at position t+1 |
| Ignore index (-100) | A label value that tells the loss to skip a position, used for padding and prompt tokens |

### 3.2 Fundamental principles

A causal model only sees tokens before the current one. A bidirectional encoder such as BERT sees both sides and is trained with masked language modeling instead. Because of the causal mask, one forward pass over a sequence of N tokens gives N−1 next token predictions in parallel, and all of them contribute to the loss.

![Causal models only seeing tokens before the current one compared with bidirectional models seeing tokens before and after](../images/causal-language-modeling-loss/1785864250915-519906007.png)

*This comparison is exactly why causal masking is essential for training a model meant to generate text left to right.*

### 3.3 Important components

- The causal attention mask that hides future tokens.
- The label shift: logits at position t are compared with the token at t+1.
- Cross entropy from the previous lesson, applied at every position and averaged over the tokens that count.
- The -100 ignore index used to drop padding and, in fine-tuning, the prompt.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Tokenise a training text into input_ids.
> - Run one forward pass with the causal mask to get logits at every position.
> - Shift: drop the last logit and the first label so position t predicts token t+1.
> - Compute cross entropy at every position whose label is not -100.
> - Average over those positions to get one loss for the batch.

### 4.2 Internal processing

In Hugging Face Transformers you pass labels equal to input_ids and the model does the shift for you. Internally it compares logits[:, :-1] with labels[:, 1:] and averages cross entropy over all labels that are not -100. Note that the loss is an average, not a sum, so it does not grow with sequence length.

![At each position predicting the next token comparing to the actual next token summing cross-entropy loss across all positions](../images/causal-language-modeling-loss/1785864252577-432393574.png)

*This flow is exactly how a single training sentence produces a full causal language modeling loss value.*

### 4.3 Data flow

Without the causal mask the model could simply copy the next token from its input and the loss would fall to near zero without learning anything. Teacher forcing feeds the true earlier tokens during training, which makes training parallel and fast, while at inference the model must use its own earlier outputs.

![Causal masking preventing the model from seeing the answer and matching how text is generated at inference](../images/causal-language-modeling-loss/1785864254571-643106855.png)

*This is exactly why causal masking during training keeps the task consistent with how the model will be used afterward.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Raw text or formatted chat examples go through the tokenizer, are padded or packed into fixed length rows, get labels with -100 where needed, and the model returns one averaged CLM loss per batch that the optimizer uses.

![A training corpus with causal masking applied loss computed at every token position model learning to generate text one token at a time](../images/causal-language-modeling-loss/1785864256230-109027007.png)

*This end-to-end view is exactly how causal language modeling loss shapes the training of most modern text-generating models.*

### 5.2 Component interaction

- The next lesson covers sequence to sequence loss, where an encoder reads an input and a decoder generates a separate output.
- This connects directly to cross entropy loss covered in the previous lesson, applied here at every token position.
- It also connects to the tokenization pipeline and sequence packing lessons from the dataset preparation module, which decide what tokens and labels reach this loss.

### 5.3 Scalability considerations

Because every position is predicted in one pass, a 4,096 token sequence gives 4,095 training signals for the cost of one forward pass. The main scaling costs are attention over long sequences and the logits tensor over a large vocabulary, not the loss itself.

### 5.4 Where it fits in production

CLM loss is the pretraining objective of decoder only LLMs and the default objective in supervised fine-tuning, usually with the prompt or system and user turns masked out.

---

## 6. Examples

### 6.1 Beginner example

A hand worked example on the sentence "the chai is hot". The model predicts three next tokens; the sequence loss is the mean of the three cross entropies, and perplexity is its exponential.

```python
import math

sentence = ["the", "chai", "is", "hot"]
prob_of_true_next_token = {
    ("the",): ("chai", 0.20),
    ("the", "chai"): ("is", 0.60),
    ("the", "chai", "is"): ("hot", 0.30),
}

losses = []
for context, (next_token, p) in prob_of_true_next_token.items():
    loss = -math.log(p)
    losses.append(loss)
    print(f"context={' '.join(context):<14} next={next_token:<5} p={p:.2f} loss={loss:.3f}")

average = sum(losses) / len(losses)
print(f"sequence loss (mean over {len(losses)} predictions) = {average:.3f}")
print(f"perplexity = {math.exp(average):.2f}")

# Output:
# context=the            next=chai  p=0.20 loss=1.609
# context=the chai       next=is    p=0.60 loss=0.511
# context=the chai is    next=hot   p=0.30 loss=1.204
# sequence loss (mean over 3 predictions) = 1.108
# perplexity = 3.03
```

### 6.2 Intermediate example

When fine-tuning on a prompt and response, set the prompt and padding positions in labels to -100 so only response tokens count. This tiny randomly initialised GPT-2 shows how many tokens count in each case.

```python
import torch
from transformers import GPT2Config, GPT2LMHeadModel

torch.manual_seed(0)
config = GPT2Config(vocab_size=100, n_positions=32, n_embd=32, n_layer=2, n_head=2,
                    bos_token_id=0, eos_token_id=0)
model = GPT2LMHeadModel(config).eval()

prompt_ids = [11, 23, 35, 47]
response_ids = [52, 64, 76]
pad_id = 0

input_ids = torch.tensor([prompt_ids + response_ids + [pad_id, pad_id]])
attention_mask = torch.tensor([[1] * 7 + [0, 0]])
labels = torch.tensor([[-100] * len(prompt_ids) + response_ids + [-100, -100]])

with torch.no_grad():
    full = model(input_ids=input_ids, attention_mask=attention_mask, labels=input_ids)
    masked = model(input_ids=input_ids, attention_mask=attention_mask, labels=labels)

print("tokens that count with labels=input_ids:", (input_ids[:, 1:] != -100).sum().item())
print("tokens that count with masked labels:   ", (labels[:, 1:] != -100).sum().item())
print(f"loss over everything incl. pads: {full.loss.item():.4f}")
print(f"loss over response tokens only:  {masked.loss.item():.4f}")

# Output:
# tokens that count with labels=input_ids: 8
# tokens that count with masked labels:    3
# loss over everything incl. pads: 4.4517
# loss over response tokens only:  4.5292
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team fine-tunes a model on internal product documentation as plain text (continued pretraining) using CLM loss over every token. They then do a second round of supervised fine-tuning on question and answer pairs with the question masked. The first round teaches facts and vocabulary; the second teaches the answer style.

---

## 7. Code Implementation

### 7.1 Complete implementation

This script builds a tiny randomly initialised GPT-2 (no download needed), lets Transformers compute the loss from labels, and then recomputes it by hand with the shift to show exactly what happens inside.

```python
import torch
import torch.nn.functional as F
from transformers import GPT2Config, GPT2LMHeadModel

torch.manual_seed(0)
config = GPT2Config(vocab_size=100, n_positions=32, n_embd=32, n_layer=2, n_head=2,
                    bos_token_id=0, eos_token_id=0)
model = GPT2LMHeadModel(config).eval()

input_ids = torch.tensor([[5, 17, 42, 8, 99, 3]])
labels = input_ids.clone()

with torch.no_grad():
    out = model(input_ids=input_ids, labels=labels)

logits = out.logits
shift_logits = logits[:, :-1, :]
shift_labels = labels[:, 1:]
manual = F.cross_entropy(shift_logits.reshape(-1, config.vocab_size), shift_labels.reshape(-1))

print("tokens predicted:", shift_labels.numel())
print(f"loss from model(labels=...): {out.loss.item():.4f}")
print(f"manual shifted cross entropy: {manual.item():.4f}")
print(f"untrained baseline ln(100):   {torch.log(torch.tensor(100.0)).item():.4f}")

# Output:
# tokens predicted: 5
# loss from model(labels=...): 4.5866
# manual shifted cross entropy: 4.5866
# untrained baseline ln(100):   4.6052
```

### 7.2 Code explanation

- GPT2Config builds a very small model with a 100 token vocabulary so the script runs on a laptop CPU.
- Passing labels=input_ids makes the model compute CLM loss itself.
- The manual version drops the last logit and the first label, flattens both and calls F.cross_entropy; the numbers match.
- Six input tokens give only five predictions, because the first token has nothing before it.
- The untrained loss is close to ln(100), the loss of a uniform guess, as expected.
- Transformers may print a short log message about loss_type on stderr; it is harmless.

### 7.3 Best coding practices

- Pass labels=input_ids and let the model shift; do not shift labels yourself as well, or the model will learn to predict two tokens ahead.
- Set padding positions in labels to -100. If the pad token equals the end of sequence token, mask only the padding, not the real end of sequence token.
- For supervised fine-tuning mask the prompt so loss is computed on the response only, unless you have a reason to train on both.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers: every ForCausalLM model computes this loss when labels are passed.
- TRL: SFTTrainer builds labels for you and can restrict loss to the completion or to assistant turns.
- PyTorch: F.cross_entropy with ignore_index=-100 is the underlying operation.

### 8.2 Frameworks

Axolotl, torchtune, Unsloth and LLaMA-Factory all use CLM loss for supervised fine-tuning and expose options for prompt masking and packing.

### 8.3 Tools

Weights & Biases and TensorBoard plot the loss curve. Logging a few generated samples at each checkpoint shows whether a falling loss is producing better text.

### 8.4 When to use each

Use CLM loss for any decoder only model that generates text left to right, both for continued pretraining on raw text and for instruction or chat fine-tuning.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- It matches how text is generated at inference, so there is no train and use mismatch.
- It needs no labels beyond the text itself, so it scales to huge corpora.
- One forward pass trains every position at once.

### 9.2 Drawbacks

- Each position sees only the left context, which is a weaker setup than a bidirectional encoder for tasks like classification or extraction.
- Teacher forcing means the model never sees its own mistakes during training, which can let small errors compound during long generations (exposure bias).
- It faithfully copies whatever is in the data, including repetition, errors and unwanted style.

### 9.3 Trade-offs

CLM loss gives up access to future context in exchange for a training task that exactly matches left to right generation and needs no labels.

### 9.4 Common mistakes

- Training on padding tokens because labels were not set to -100.
- Shifting labels manually and then letting the model shift again.
- Training on the prompt during SFT when only the response should be learned.
- Comparing losses between runs that mask different tokens; the numbers are averages over different sets and are not directly comparable.

---

## 10. Best Practices

### 10.1 Industry standards

Decoder only models are pretrained with CLM loss on all tokens and fine-tuned with CLM loss on response tokens. Validation loss and perplexity on held out text are the standard health checks.

### 10.2 Optimization techniques

Data quality matters more than any loss tweak, because CLM teaches the model to reproduce its data. Packing several short examples into one row (with correct attention boundaries) avoids wasting compute on padding.

### 10.3 Performance recommendations

Track validation loss on held out examples in the same format as training and stop or roll back when it starts rising.

---

## 11. Real Company Usage

### 11.1 Google

Google's Gemma models are decoder only transformers trained with a next token prediction objective, as described in the Gemma technical reports.

### 11.2 OpenAI

OpenAI's GPT papers, starting with GPT-1 in 2018, describe training by maximising the likelihood of each next token given the previous ones.

### 11.3 Meta

Meta's Llama papers train with next token prediction, and Meta's torchtune SFT recipes compute CLM loss with prompt masking options.

### 11.4 Hugging Face

Every AutoModelForCausalLM in Hugging Face Transformers computes CLM loss with the label shift and -100 masking built in, and TRL's SFTTrainer builds the labels.

### 11.5 Mistral AI

Mistral's open models are decoder only transformers trained on next token prediction, and its open source mistral-finetune repository fine-tunes them with CLM loss on the assistant tokens.

### 11.6 Alibaba Qwen

Alibaba's Qwen models are decoder only language models pretrained with next token prediction and fine-tuned with the same loss on chat data.

### 11.7 Production architecture

A typical pipeline tokenises with the model's chat template, masks prompt and padding positions with -100, packs or pads to a fixed length and logs training and validation CLM loss per step.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small script that fine-tunes a tiny GPT-2 on a few hundred lines of text with CLM loss and compares training on everything against training on responses only.

### 12.2 Step-by-step implementation

1. Create a tiny GPT2Config model as in section 7 and a small text dataset.
2. Train with labels=input_ids and record loss and a few generated samples.
3. Retrain with the prompt and padding masked to -100 and compare.
4. Check that the initial loss is near ln(vocabulary size).

### 12.3 Production-ready approach

In production, use the model's chat template, let TRL or your framework build masked labels, check a decoded example of labels before training and track validation loss with sample generations.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a pad token equal to the end of sequence token. Masking every pad then also masks the real end of sequence token, so the model never learns to stop and keeps generating.

### 13.2 Debugging techniques

Decode one batch and print which tokens have labels other than -100. This single check catches most masking bugs before any GPU time is spent.

### 13.3 Monitoring

Track CLM loss on both training and validation data, along with perplexity and the number of tokens that counted in each batch.

### 13.4 Logging

Log loss at regular intervals together with a few generated samples, so you can see whether lower loss means better text.

### 13.5 Security

CLM training memorises rare strings in the data. Remove personal data, API keys and secrets from training text, since the model can later reproduce them word for word.

### 13.6 Cost optimization

Masking the prompt and packing short examples both make each GPU hour train on more of the tokens you actually care about.

---

## 14. Summary

### 14.1 Key takeaways

- CLM loss is the average cross entropy of predicting each next token from the tokens before it.
- A causal mask hides future tokens, and labels are shifted by one position.
- Labels of -100 skip padding and, in fine-tuning, the prompt.
- It is the standard objective for decoder only LLMs.

### 14.2 Important points to remember

- Pass labels=input_ids and let the model shift them.
- Mask padding without masking the real end of sequence token.
- Losses are only comparable between runs that count the same tokens.
- The next lesson covers sequence to sequence loss, where an encoder reads the input and a decoder generates a separate output.

### 14.3 Quick revision

Causal language modeling loss averages next token cross entropy over every position of a sequence, using a causal mask and a one position label shift. Masking padding and prompt tokens with -100 decides what the model learns. The next lesson covers sequence to sequence loss, where an encoder reads the input and a decoder generates a separate output.

