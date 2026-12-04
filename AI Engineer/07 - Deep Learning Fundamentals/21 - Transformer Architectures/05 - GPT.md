# GPT

*AI Engineer › Deep Learning Fundamentals › Transformer Architectures* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/gpt

The previous lesson covered BERT the landmark encoder-only model for understanding. GPT is the landmark decoder-only family built for generation. It uses the decoder-only design from earlier in this module and is trained only to predict the next token.

![Text so far used by a decoder to predict the next token repeated to generate text as in GPT](../images/gpt/1785843903227-393188902.png)

*This is exactly what GPT does: it repeatedly predicts the next token to generate text one step at a time.*

---

## 1. Introduction

### 1.1 What is it?

GPT stands for Generative Pre-trained Transformer. It is a family of decoder-only models from OpenAI. Each model is a stack of transformer decoder layers with causal self-attention and no encoder. It is pretrained on a very large amount of text with one objective: predict the next token given all the tokens before it. The table below shows how the family grew.

| Model | Year | Parameters | What it showed |
|---|---|---|---|
| GPT-1 | 2018 | About 117 million | Generative pretraining followed by fine-tuning works for many tasks |
| GPT-2 | 2019 | Up to 1.5 billion | A larger model trained on web text can do some tasks zero-shot from a prompt alone |
| GPT-3 | 2020 | 175 billion | Few-shot learning from examples in the prompt without changing weights |
| InstructGPT | 2022 | 1.3 to 175 billion | Fine-tuning on human demonstrations and RLHF makes models follow instructions |
| GPT-4 | 2023 | Not disclosed | Much stronger reasoning and image input though architecture details were not published |

### 1.2 Why does it exist?

GPT exists because next token prediction needs no labelled data. Any text gives a training example at every position. OpenAI's papers showed that as these models grew in size and data they could handle tasks they were never explicitly trained for. A user could describe the task in the prompt and the model would continue the text with an answer.

### 1.3 Why should you learn it?

Most chat assistants and coding assistants today are GPT-style decoder-only models. Understanding GPT explains how prompting few-shot examples and instruction tuning work and why these models sometimes produce confident but wrong answers.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Someone who has read an enormous number of books and articles develops a broad general sense of language facts and reasoning simply from repeated exposure. GPT develops this same kind of broad capability through the simple repeated task of predicting the next word at massive scale.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants a model capable of flexible open-ended conversation and text generation across many topics without needing a separate model for every possible task. GPT provides exactly this kind of broad general-purpose generation capability.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without GPT's demonstration it might not have been clear that simple next-word prediction scaled up enormously could produce such broadly capable language models.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| GPT | Generative Pre-trained Transformer a decoder-only model family from OpenAI |
| Next token prediction | Pretraining by predicting each token from all the tokens before it |
| Byte-level BPE | The subword tokeniser used by GPT-2 and GPT-3 with a vocabulary of 50,257 tokens |
| Zero-shot | Doing a task from an instruction alone with no examples |
| Few-shot or in-context learning | Doing a task after seeing a few examples inside the prompt with no weight updates |
| Perplexity | The exponential of the average next token loss where lower means the model finds the text more predictable |
| Instruction tuning and RLHF | Extra training on human-written answers and human preferences so the model follows instructions |

### 3.2 Fundamental principles

GPT is pretrained by reading text and predicting the next token at every position. The loss is the cross-entropy between the predicted distribution and the real next token. Because of the causal mask one forward pass over a sequence of 1,024 tokens gives 1,024 training predictions at once.

![Reading a huge amount of text one word at a time at each point predicting the very next word and repeated billions of times this building broad knowledge](../images/gpt/1785773112818-423671361.png)

*This simple repeated next-word prediction task is exactly what makes GPT's decoder-only design covered in an earlier lesson so effective at scale.*

### 3.3 Important components

- The decoder-only architecture with causal self-attention.
- Next token prediction as the only pretraining objective.
- Scale in parameters data and compute which the GPT papers showed brings new abilities.
- For chat models an extra stage of instruction tuning and preference training on top of the base model.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Pretrain the base model on a large text corpus with next token prediction.
> - Optionally fine-tune it on instruction and answer pairs and align it with human preferences to make it a helpful assistant.
> - Give the model a prompt which may include instructions and examples.
> - Generate the response one token at a time using a decoding strategy such as greedy search or sampling.

### 4.2 Internal processing

GPT-2 and GPT-3 apply layer normalisation before each attention and feed-forward block which makes deep stacks easier to train. Positions are learned embeddings. Each layer has causal multi-head self-attention followed by a feed-forward network. The final hidden state goes through a projection that shares weights with the token embedding matrix to give logits over the vocabulary.

### 4.3 Data flow

During pretraining a batch of text sequences flows through the stack and the loss is averaged over every position. At inference a prompt flows in and the model returns logits for the next token. A decoding strategy picks one token which is appended and the loop continues until an end token or a length limit.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Small GPT models have modest language ability while large GPT models show much richer reasoning and knowledge. The GPT-3 paper reported that few-shot performance on many tasks kept rising as the model grew from 125 million to 175 billion parameters.

![Small GPT models having modest language ability large GPT models showing much richer reasoning and knowledge and scaling up consistently unlocking more capability](../images/gpt/1785773114233-491634438.png)

*This consistent relationship between scale and capability is one of GPT's most influential findings shaping how the entire field approaches building larger language models.*

### 5.2 Component interaction

- GPT is the best-known implementation of the decoder-only design.
- BERT from the previous lesson reads in both directions for understanding while GPT reads left to right for generation.
- T5 in the next lesson frames every task as text to text using an encoder-decoder.

### 5.3 Scalability considerations

GPT-style models drove research on scaling laws. Work published by OpenAI in 2020 found that loss falls smoothly as a power law with more parameters data and compute. Later work by DeepMind on the Chinchilla model in 2022 showed that many large models were undertrained and that data should grow along with model size.

### 5.4 Where it fits in production

GPT-style models power chat assistants coding assistants AI agents and text generation features. Most are reached through hosted APIs while open decoder-only models are self-hosted.

---

## 6. Examples

### 6.1 Beginner example

Load GPT-2 small and look at its configuration. The last line shows the byte-level BPE tokeniser at work.

```python
from transformers import AutoTokenizer, AutoModelForCausalLM

tokenizer = AutoTokenizer.from_pretrained("gpt2")
model = AutoModelForCausalLM.from_pretrained("gpt2")

cfg = model.config
print("Layers:", cfg.n_layer)
print("Attention heads:", cfg.n_head)
print("Hidden size:", cfg.n_embd)
print("Context length:", cfg.n_positions)
print("Vocabulary:", cfg.vocab_size)
print("Parameters:", f"{sum(p.numel() for p in model.parameters()):,}")
print(tokenizer.tokenize("Namaste from Bengaluru"))
```

```text
Layers: 12
Attention heads: 12
Hidden size: 768
Context length: 1024
Vocabulary: 50257
Parameters: 124,439,808
['N', 'am', 'aste', 'Ġfrom', 'ĠBengal', 'uru']
```

The Ġ symbol marks a token that starts with a space. Indian words such as Namaste are split into several pieces because they were rare in the English web text GPT-2 was trained on.

### 6.2 Intermediate example

GPT's training objective is next token loss. You can compute it yourself by passing the same ids as labels. The model shifts them by one position internally. A natural sentence gets a much lower loss than the same words scrambled because the model has learned which tokens usually follow which.

```python
import math
import torch
from transformers import AutoTokenizer, AutoModelForCausalLM

tokenizer = AutoTokenizer.from_pretrained("gpt2")
model = AutoModelForCausalLM.from_pretrained("gpt2")
model.eval()

def perplexity(text):
    ids = tokenizer(text, return_tensors="pt")["input_ids"]
    with torch.no_grad():
        loss = model(input_ids=ids, labels=ids).loss
    return loss.item(), math.exp(loss.item())

for text in ["The train to Delhi was late by two hours.",
             "Delhi hours two train by the late to was."]:
    loss, ppl = perplexity(text)
    print(f"loss {loss:.2f}  perplexity {ppl:.1f}  {text}")
```

```text
loss 4.05  perplexity 57.3  The train to Delhi was late by two hours.
loss 7.93  perplexity 2786.2  Delhi hours two train by the late to was.
```

Perplexity is exp of the loss. A perplexity of 57 means the model is on average about as unsure as choosing among 57 equally likely tokens. Pretraining is the process of pushing this number down across billions of sentences.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> ChatGPT launched in November 2022 on a GPT-3.5 model fine-tuned with the InstructGPT recipe. The base model was trained on next token prediction. It was then fine-tuned on human-written answers and trained with reinforcement learning from human feedback so it answers questions instead of just continuing text.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example that samples text from GPT-2 at two temperatures. Low temperature makes the output safer and more repetitive. High temperature makes it more varied and less coherent.

```python
import torch
from transformers import AutoTokenizer, AutoModelForCausalLM

tokenizer = AutoTokenizer.from_pretrained("gpt2")
model = AutoModelForCausalLM.from_pretrained("gpt2")

inputs = tokenizer("Once upon a time in a small village", return_tensors="pt")

for temperature in [0.3, 1.2]:
    torch.manual_seed(0)
    outputs = model.generate(
        **inputs,
        max_new_tokens=25,
        do_sample=True,
        temperature=temperature,
        top_p=0.9,
        pad_token_id=tokenizer.eos_token_id,
    )
    print(f"temperature {temperature}:")
    print(tokenizer.decode(outputs[0], skip_special_tokens=True))
    print()
```

One run on a CPU printed the text below. Sampled text can differ across library versions and hardware even with the same seed.

```text
temperature 0.3:
Once upon a time in a small village, a young boy was brought up in a small village. He was told that he had to go to a school for the

temperature 1.2:
Once upon a time in a small village a man sat with a baby in his arms at a table, looking at the babies baby, while he ate and talked to
```

### 7.2 Code explanation

- AutoModelForCausalLM loads GPT-2 with its language modelling head.
- do_sample=True turns on sampling. Without it generate uses greedy decoding.
- temperature divides the logits before softmax. Values below 1 sharpen the distribution and values above 1 flatten it.
- top_p=0.9 keeps only the smallest set of tokens whose probabilities add up to 0.9 and samples from them.
- torch.manual_seed makes the run repeatable on the same setup and pad_token_id avoids a warning because GPT-2 has no padding token.

### 7.3 Best coding practices

- Use an instruction-tuned model for question answering and chat. Base GPT-2 only continues text.
- Use low temperature or greedy decoding for factual extraction and code and higher temperature for creative writing.
- Always set max_new_tokens.
- Put clear instructions and a few examples in the prompt before deciding to fine-tune.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers provides GPT-2 and many open GPT-style models.
- The OpenAI Python SDK gives access to OpenAI's hosted GPT models through the Responses and Chat Completions APIs.
- tiktoken implements the BPE tokenisers used by OpenAI models so you can count tokens before a call.

### 8.2 Frameworks

Serving engines such as vLLM and llama.cpp run open GPT-style models. Cloud platforms such as Azure OpenAI also offer hosted GPT models.

### 8.3 Tools

Prompt testing and evaluation tools help compare prompts and settings on a fixed set of inputs before shipping a change.

### 8.4 When to use each

Use a GPT-style model for open-ended generation chat summarisation by prompting and agents. Use a fine-tuned encoder such as BERT when you only need a label for millions of inputs at low cost.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Broad language ability from a simple objective on unlabelled text.
- One model handles many tasks through prompting zero-shot or few-shot.
- Easy to adapt further with instruction tuning or fine-tuning.

### 9.2 Drawbacks

- Can generate fluent text that is factually wrong.
- Large models need significant compute for training and inference.
- Knowledge is frozen at the training cutoff unless retrieval or tools are added.
- Each token only sees earlier tokens so understanding is one-directional.

### 9.3 Trade-offs

GPT-style models give up the bidirectional reading of BERT in exchange for a single interface that can generate any text. At large scale this trade has proved very powerful.

### 9.4 Common mistakes

- Trusting generated facts without checking them.
- Expecting a base model to follow instructions like a chat model.
- Using a high temperature for tasks that need exact answers.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice is to start from an instruction-tuned GPT-style model through an API or an open checkpoint and improve results with prompting retrieval and evaluation before fine-tuning.

### 10.2 Optimization techniques

Write clear prompts with examples tune temperature and top_p for the task and stream tokens to users so responses feel fast.

### 10.3 Performance recommendations

Choose the smallest model that meets the quality bar. Cache responses for repeated prompts and keep prompts short.

---

## 11. Real Company Usage

### 11.1 Google

Google's Gemini and Gemma models are large decoder-only transformers trained with next token prediction like GPT.

### 11.2 OpenAI

OpenAI introduced GPT-1 in 2018 GPT-2 in 2019 and GPT-3 in 2020 and published InstructGPT in 2022. ChatGPT launched in November 2022.

### 11.3 Meta

Meta's Llama models released from 2023 onwards follow the same GPT-style decoder-only recipe with changes such as rotary position embeddings and RMSNorm.

### 11.4 EleutherAI

EleutherAI released open GPT-style models such as GPT-Neo GPT-J and GPT-NeoX in 2021 and 2022 so researchers could study this design without API access.

### 11.5 GitHub

GitHub Copilot launched in 2021 on OpenAI Codex a GPT model fine-tuned on public code.

### 11.6 Microsoft

Microsoft is a major investor in OpenAI and offers GPT models through Azure OpenAI and in products such as Microsoft Copilot.

### 11.7 Production architecture

A typical production setup sends a prompt to a hosted or self-hosted GPT-style model with token limits streams the response and logs token usage for cost tracking.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool that measures how GPT-2 output changes with temperature and top_p and also computes perplexity for a set of sentences.

### 12.2 Step-by-step implementation

1. Load GPT-2 with AutoModelForCausalLM.
2. Generate from three prompts at temperatures 0.3 0.7 and 1.2 with a fixed seed.
3. Count repeated phrases in each output and rate coherence by reading.
4. Compute perplexity for normal and scrambled sentences.
5. Write down which settings you would use for a support bot and which for a story writer.

### 12.3 Production-ready approach

A production-ready version uses an instruction-tuned model sets max_new_tokens and temperature per use case streams output and logs prompts outputs and token counts.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is trusting generated content as accurate. Another is a mismatch between the chat template and the model which leads to rambling or role confusion.

### 13.2 Debugging techniques

If output is off-topic print the exact prompt the model received. If it repeats lower temperature less or add a repetition penalty. If it stops too early check max_new_tokens and stop tokens.

### 13.3 Monitoring

Monitor answer quality on a fixed evaluation set and track tokens per request latency and error rates.

### 13.4 Logging

Log prompts outputs model version and generation settings so issues can be reproduced.

### 13.5 Security

Generated text can be biased or unsafe and prompts can contain injected instructions from untrusted content. Filter outputs and never let model output trigger actions without checks.

### 13.6 Cost optimization

Cost grows with input and output tokens. Choose smaller models where possible limit output length and reuse cached answers.

---

## 14. Summary

### 14.1 Key takeaways

- GPT is a decoder-only model family pretrained with next token prediction.
- GPT-2 showed zero-shot ability and GPT-3 showed few-shot in-context learning at scale.
- Instruction tuning and RLHF turned GPT base models into assistants such as ChatGPT.

### 14.2 Important points to remember

- Base GPT models continue text while instruction-tuned models follow instructions.
- Temperature and top_p change how the next token is picked.
- The next lesson covers T5 which frames every task as text to text.

### 14.3 Quick revision

GPT is a landmark decoder-only model pretrained through simple next-word prediction with scale consistently unlocking richer language ability. The next lesson covers T5 that unifies many different language tasks under a single consistent encoder-decoder framework.

