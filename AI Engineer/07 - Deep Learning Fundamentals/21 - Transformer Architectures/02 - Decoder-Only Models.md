# Decoder-Only Models

*AI Engineer › Deep Learning Fundamentals › Transformer Architectures* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/decoder-only-models

The previous lesson covered encoder-only models an architecture specialized for understanding. Decoder-only models take the opposite approach an architecture specialized for generation instead with no separate encoder at all.

![Prompt text processed using only a decoder stack generating text autoregressively](../images/decoder-only-models/1785843898281-399758106.png)

*This is exactly what decoder only models do: they use just the decoder to generate text one token at a time.*

---

## 1. Introduction

### 1.1 What is it?

A decoder-only model is a stack of transformer decoder layers that use causal self-attention only. There is no separate encoder and no cross-attention. The model is trained on one simple job. Given all the tokens so far it predicts the next token. At inference time it repeats that job in a loop to write text one token at a time.

GPT-2 (2019) GPT-3 (2020) Llama Mistral Qwen Gemma and DeepSeek are all decoder-only models. Almost every chat model you will call through an API in this course belongs to this family.

### 1.2 Why does it exist?

Decoder-only models exist because next token prediction is a training task that needs no labels. Any text on the internet already contains the answer for every position. This lets a model learn from trillions of tokens. The same design then handles many tasks without a new head because translation summarisation question answering and chat can all be written as text that the model continues.

### 1.3 Why should you learn it?

When you call a chat API or run an open model locally you are using a decoder-only model. Understanding how it generates tokens explains why output length drives cost and latency why the context window has a limit and what settings like temperature actually change. GPT gets its own lesson later in this module.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A storyteller continuing a tale word by word based purely on everything told so far without needing to first separately understand some completely different input document. A decoder-only model generates text in this same purely continuation-based way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team building a conversational assistant wants a model that can continue an open-ended conversation naturally without needing a rigid separate input-output structure. Decoder-only models are specifically designed for exactly this kind of flexible open-ended generation.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without decoder-only models flexible open-ended text generation would require the extra complexity of a separate encoder that many generation tasks do not actually need.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Decoder-only model | A transformer that uses only causal self-attention and predicts the next token |
| Causal self-attention | Attention where each position can only see itself and earlier positions |
| Autoregressive generation | Generating one token at a time and feeding each new token back as input |
| Prompt | The starting text that the model continues |
| Logits | Raw scores the model gives to every token in the vocabulary for the next position |
| Context window | The maximum number of tokens the model can read at once including its own output |
| KV cache | Stored keys and values from earlier tokens so they are not recomputed at every generation step |

### 3.2 Fundamental principles

The original transformer decoder has two attention blocks per layer. Masked self-attention looks at earlier output tokens and cross-attention looks at the encoder output. A decoder-only model removes the encoder and the cross-attention block. Each layer keeps only causal self-attention and the feed-forward network. The prompt and the generated text live in one sequence.

![A full transformer decoder using cross attention over a separate encoder a decoder-only model removing cross attention and the encoder entirely and being left with just causal self-attention](../images/decoder-only-models/1785772856817-405922428.png)

*This simplification removing the encoder and cross attention entirely is exactly what defines decoder-only models as their own distinct architecture family.*

### 3.3 Important components

- Token embeddings plus position information. Modern models usually use rotary position embeddings while GPT-2 used learned positions.
- A stack of decoder layers each with causal self-attention and a feed-forward network.
- A language modelling head that maps the final hidden vector to one logit per vocabulary token.
- A decoding strategy such as greedy search or sampling that picks the next token from those logits.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Tokenise the prompt into token ids.
> - Pass the ids through the stack of decoder layers with causal self-attention.
> - Read the logits at the last position and turn them into probabilities with softmax.
> - Pick the next token using greedy choice or sampling.
> - Append the token to the sequence and repeat until an end token or the length limit is reached.

### 4.2 Internal processing

During training the whole sequence is processed in parallel. The causal mask from the earlier lesson on causal masking makes sure position t only sees positions up to t. So one forward pass gives a next token prediction at every position. During generation the model runs once for the prompt and then once per new token. A KV cache keeps the keys and values of earlier tokens so each new step only computes attention for the newest token.

### 4.3 Data flow

Token ids flow into embeddings then through every decoder layer. The final hidden state at the last position goes into the language modelling head. Its output is a vector of logits as long as the vocabulary which is 50,257 for GPT-2. The chosen token id is appended to the input and the loop continues.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A decoder-only model predicts the next token based on everything written so far adds that token to the sequence and repeats generating one token at a time.

![Predicting the next token based on everything written so far adding that token to the sequence and repeating generating one token at a time](../images/decoder-only-models/1785772858183-533405830.png)

*This step-by-step generation cycle is exactly how decoder-only models like GPT covered in a later lesson produce their output.*

### 5.2 Component interaction

- Decoder-only models use only the decoder's self-attention covered in an earlier module without cross attention.
- GPT covered in a later lesson is the most well-known decoder-only model family.
- Encoder-decoder models covered in the next lesson combine both halves back together.

### 5.3 Scalability considerations

Decoder-only models scale well because the training objective is simple and uses raw text without labels. This is why the largest language models today use this design. The costs are at inference. Output tokens are produced one after another so a long answer takes longer. The KV cache grows with the length of the context and uses a lot of GPU memory at long context lengths.

### 5.4 Where it fits in production

Decoder-only models power chat assistants coding assistants and AI agents. They also handle many tasks that once needed separate models such as summarisation extraction and translation simply through prompting.

---

## 6. Examples

### 6.1 Beginner example

Before generating full sentences look at what the model actually outputs in one forward pass. It gives a score for every token in the vocabulary. Here GPT-2 small scores the next token after a short prompt.

```python
from transformers import AutoTokenizer, AutoModelForCausalLM
import torch

tokenizer = AutoTokenizer.from_pretrained("gpt2")
model = AutoModelForCausalLM.from_pretrained("gpt2")
model.eval()

inputs = tokenizer("The capital of India is", return_tensors="pt")
with torch.no_grad():
    logits = model(**inputs).logits

print("Logits shape:", tuple(logits.shape))
next_token_probs = torch.softmax(logits[0, -1], dim=-1)
top = torch.topk(next_token_probs, 5)
for p, idx in zip(top.values, top.indices):
    print(repr(tokenizer.decode(idx)), round(p.item(), 3))
```

```text
Logits shape: (1, 5, 50257)
' the' 0.113
' a' 0.058
' home' 0.042
' India' 0.041
' now' 0.033
```

The shape is (batch size, prompt length, vocabulary size). There is a prediction at every position but only the last one is used to continue the text. GPT-2 small is a 124 million parameter base model from 2019 so it does not answer New Delhi. It only continues text in a plausible way. Larger and instruction-tuned models give far better answers using the same mechanism.

### 6.2 Intermediate example

Now write the generation loop by hand. Each step runs the model picks the highest scoring token appends it and runs again. This is greedy decoding.

```python
from transformers import AutoTokenizer, AutoModelForCausalLM
import torch

tokenizer = AutoTokenizer.from_pretrained("gpt2")
model = AutoModelForCausalLM.from_pretrained("gpt2")
model.eval()

ids = tokenizer("Python is a programming language that", return_tensors="pt")["input_ids"]
for step in range(8):
    with torch.no_grad():
        logits = model(input_ids=ids).logits
    next_id = logits[0, -1].argmax()
    ids = torch.cat([ids, next_id.view(1, 1)], dim=1)
    print(step + 1, repr(tokenizer.decode(next_id)))

print(tokenizer.decode(ids[0]))
```

```text
1 ' is'
2 ' designed'
3 ' to'
4 ' be'
5 ' used'
6 ' in'
7 ' a'
8 ' variety'
Python is a programming language that is designed to be used in a variety
```

This loop recomputes the whole sequence at every step which is wasteful. The generate method in the next section does the same thing with a KV cache.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Chat assistants are decoder-only models. The app turns the conversation into one long token sequence using a chat template with markers for system user and assistant turns. The model then generates the assistant reply one token at a time and the app streams each token to the screen as it arrives. That is why answers appear word by word.

---

## 7. Code Implementation

### 7.1 Complete implementation

The generate method wraps the loop from the intermediate example. With do_sample=False it uses greedy decoding so the output matches the hand-written loop exactly.

```python
from transformers import AutoTokenizer, AutoModelForCausalLM

tokenizer = AutoTokenizer.from_pretrained("gpt2")
model = AutoModelForCausalLM.from_pretrained("gpt2")

inputs = tokenizer("Python is a programming language that", return_tensors="pt")
outputs = model.generate(
    **inputs,
    max_new_tokens=8,
    do_sample=False,
    pad_token_id=tokenizer.eos_token_id,
)

print(tokenizer.decode(outputs[0], skip_special_tokens=True))
```

```text
Python is a programming language that is designed to be used in a variety
```

### 7.2 Code explanation

- AutoModelForCausalLM loads a decoder-only model with its language modelling head.
- generate runs the token by token loop and uses a KV cache so earlier tokens are not recomputed.
- max_new_tokens limits only the newly generated tokens and not the prompt.
- do_sample=False gives greedy decoding which is deterministic. Setting do_sample=True with a temperature gives varied output.
- GPT-2 has no padding token so passing pad_token_id=tokenizer.eos_token_id avoids a warning.

### 7.3 Best coding practices

- Always set max_new_tokens so output length and cost stay bounded.
- For chat models build the prompt with tokenizer.apply_chat_template instead of joining strings by hand.
- Use greedy decoding or a low temperature for extraction and code and higher temperature for creative text.
- Start from a pretrained model and use prompting first. Fine-tune only when prompting is not enough.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers for loading and running open decoder-only models such as GPT-2 Llama Qwen and Mistral.
- vLLM and Text Generation Inference for high throughput serving with batching and paged KV caches.
- llama.cpp and Ollama for running quantised models on laptops and CPUs.

### 8.2 Frameworks

PyTorch underlies most open checkpoints. Hosted APIs such as those from OpenAI Anthropic and Google serve decoder-only models behind a simple HTTP interface so you do not manage the model yourself.

### 8.3 Tools

Tokenizer tools such as tiktoken help count tokens before a call. Evaluation tools that compare outputs against reference answers or use another model as a judge help measure generation quality.

### 8.4 When to use each

Use a decoder-only model for open-ended generation chat code and tasks that can be phrased as a prompt. For high volume classification or embeddings a small encoder-only model from the previous lesson is usually cheaper.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- One model handles many tasks through prompting without a task-specific head.
- Training needs only raw text because the next token is always the label.
- Scales very well to large model sizes and long training runs.

### 9.2 Drawbacks

- Generation is sequential so long outputs mean high latency.
- Each token only sees tokens to its left which is a weaker fit for pure understanding tasks than a bidirectional encoder.
- Large models need expensive GPUs and the KV cache grows with context length.
- The model can produce fluent text that is factually wrong.

### 9.3 Trade-offs

Decoder-only models trade the bidirectional reading of an encoder for one general purpose generation interface. In practice large decoder-only models still do well on understanding tasks but at a much higher cost per input than a small encoder.

### 9.4 Common mistakes

- Calling a large generative model for high volume classification that a small encoder could do cheaply.
- Not setting max_new_tokens which leads to long and costly outputs.
- Expecting a base model such as GPT-2 to follow instructions. Only instruction-tuned models behave like assistants.

---

## 10. Best Practices

### 10.1 Industry standards

Teams usually start with an instruction-tuned decoder-only model through an API or an open model and improve results with prompting and retrieval before considering fine-tuning. GPT gets its own lesson later in this module.

### 10.2 Optimization techniques

Use KV caching continuous batching and quantisation to serve more requests per GPU. Serving libraries such as vLLM do all three.

### 10.3 Performance recommendations

Pick the smallest model that meets your quality target. Keep prompts short and stream tokens to the user so the first words appear quickly even when the full answer takes longer.

---

## 11. Real Company Usage

### 11.1 Google

Google's Gemma open models are decoder-only. Google published PaLM in 2022 as a decoder-only model.

### 11.2 OpenAI

OpenAI's GPT series from GPT-1 in 2018 to GPT-3 in 2020 is decoder-only as described in the published papers. GPT gets its own lesson later in this module.

### 11.3 Meta

Meta's Llama family of open models released from 2023 onwards uses a decoder-only design.

### 11.4 Mistral AI

Mistral AI released Mistral 7B in 2023 as an open decoder-only model that used grouped-query attention and sliding window attention for faster inference.

### 11.5 Alibaba

Alibaba's Qwen family of open models is decoder-only and is widely used for local and self-hosted deployments.

### 11.6 Microsoft

Microsoft's Phi series of small language models are decoder-only models designed to run on modest hardware.

### 11.7 Production architecture

A typical production setup puts a decoder-only model behind a serving layer such as vLLM or a hosted API. Requests are batched continuously and responses are streamed. Limits on input and output tokens keep latency and cost predictable.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small command line tool that compares greedy decoding and sampling with GPT-2 on several prompts and records how the output changes.

### 12.2 Step-by-step implementation

1. Load GPT-2 with AutoModelForCausalLM.
2. Write five prompts on different topics.
3. Generate with do_sample=False and then with do_sample=True at temperature 0.7 and 1.2.
4. Count repeated phrases and note which settings give coherent text.
5. Repeat with a small instruction-tuned model and compare how well it follows a direct question.

### 12.3 Production-ready approach

A production-ready version serves the model through vLLM or a hosted API sets token limits streams output and logs token counts for every request.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs include forgetting max_new_tokens using a base model where an instruction-tuned model is needed and building chat prompts without the model's chat template which leads to rambling replies.

### 13.2 Debugging techniques

If the output repeats itself try sampling with a moderate temperature or a repetition penalty. If answers are off topic inspect the exact token sequence sent to the model after the chat template is applied.

### 13.3 Monitoring

Monitor tokens in and out per request time to first token and tokens per second. These numbers drive both cost and user experience.

### 13.4 Logging

Log prompts outputs token counts model version and generation settings so a bad answer can be reproduced later.

### 13.5 Security

Generated text can contain wrong facts or unsafe content and prompts can carry injected instructions from untrusted documents. Filter outputs and never let generated text run actions without checks.

### 13.6 Cost optimization

Cost grows with input and output tokens. Shorter prompts strict max_new_tokens smaller models and caching of repeated prompts all reduce cost.

---

## 14. Summary

### 14.1 Key takeaways

- Decoder-only models use only causal self-attention with no separate encoder.
- They generate text autoregressively one token at a time.
- GPT Llama Mistral Qwen and Gemma are all decoder-only models and GPT gets its own lesson later in this module.

### 14.2 Important points to remember

- Each step outputs logits over the whole vocabulary and a decoding strategy picks one token.
- Generation is sequential during inference and a KV cache avoids recomputing earlier tokens.
- The next lesson covers encoder-decoder models that combine both halves.

### 14.3 Quick revision

Decoder-only models use just causal self-attention with no separate encoder generating text autoregressively one token at a time. The next lesson covers encoder-decoder models that combine both the understanding and generation halves back together into a single architecture.

