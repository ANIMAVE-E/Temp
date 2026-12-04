# Decoder Models

*AI Engineer › Fine-Tuning › Foundation Models & LLM Basics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/decoder-models

The previous lesson covered encoder models which read the whole input at once. This lesson covers decoder models which are the base of GPT and Llama and Gemma and almost every chat LLM you will fine-tune. They see only earlier tokens and generate text one token at a time.

![Prompt text processed by only a decoder stack with causal context generating text one token at a time](../images/decoder-models/1785846781000-134010254.png)

*This is exactly what a decoder model is: it generates text step by step seeing only what came before at each point.*

---

## 1. Introduction

### 1.1 What is it?

A decoder model or decoder only transformer is a stack of transformer layers with a causal mask. Each position can attend only to itself and positions before it. The model is pretrained to predict the next token and it generates text by predicting one token then appending it and predicting again.

### 1.2 Why does it exist?

Decoders exist because generation must work left to right. When writing token five the model cannot see tokens six onwards since they do not exist yet. Training with a causal mask matches training to how the model is used and lets every position in a sequence be a training example in one pass.

### 1.3 Why should you learn it?

Most fine-tuning in this course targets decoder models. Knowing how the causal mask and next token loss and generation loop work explains how SFT data is formatted and why generation is slower than classification and why tricks like the KV cache matter for serving.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A commentator on a live cricket match describes each ball as it happens. They build on everything already said but cannot talk about the next ball before it is bowled. A decoder writes text the same way: every new word depends only on the words already produced.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A travel company wants an assistant that writes itinerary emails in its own style. That needs open ended generation which an encoder cannot do. The team fine-tunes an open decoder model on 3,000 approved itineraries so it writes in their format while the generation loop handles any length of trip within the context window.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The previous lesson showed that encoders are best for understanding fixed inputs. Decoders are the other main family. Together they explain why there are two kinds of models to choose from when you plan a fine-tuning project.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Causal mask | A mask in self-attention that blocks each position from seeing later positions |
| Next token prediction | The pretraining task of predicting each token from the tokens before it |
| Autoregressive generation | Producing output one token at a time and feeding each new token back in as input |
| Logits | Raw scores over the whole vocabulary for the next token |
| Context window | The maximum number of tokens the model can handle at once including prompt and output |
| KV cache | Stored attention keys and values for earlier tokens so they are not recomputed at every generation step |
| Sampling settings | Rules such as greedy or temperature and top-p that pick the next token from the logits |

### 3.2 Fundamental principles

A decoder sees only earlier tokens at each position while an encoder sees the whole input. In training the causal mask lets the model learn to predict every next token in a sequence in parallel. In generation it must still run one step per new token because each step needs the token chosen in the step before.

![A decoder model seeing only what came before compared with an encoder model seeing the whole input at once](../images/decoder-models/1785846786099-773078700.png)

*This comparison is exactly why decoder models suit generation so well: they naturally build output one step at a time just as generation itself works.*

### 3.3 Important components

- Causal self-attention layers that restrict each position to earlier context.
- A language modelling head that turns the last hidden vector into logits over the vocabulary.
- A generation loop with a sampling rule and a KV cache that produces text token by token.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The prompt is tokenized and passed through the model in one pass. This fills the KV cache.
> - The logits at the last position are turned into the next token using greedy choice or sampling.
> - The new token is appended and only that token is passed through the model using the cached keys and values.
> - Steps 2 and 3 repeat until an end token or a max token limit is reached.

### 4.2 Internal processing

The first pass over the prompt is fast because all prompt tokens are processed together. After that each new token needs its own forward pass. This is why time to first token and tokens per second are measured separately when serving LLMs.

![Tokens generated so far attending only to earlier tokens predicting the next token repeating to build full text](../images/decoder-models/1785846784509-759673572.png)

*This flow is exactly the standard decoder model pattern generating text step by step through repeated next token prediction.*

### 4.3 Data flow

Base decoders are pretrained only on next token prediction so they continue text rather than follow instructions. Chat models are the same decoders after SFT on instruction data and preference tuning. When you fine-tune you usually start from such an instruct model and train on prompt and response pairs often with the loss computed only on the response tokens.

![Decoder model strengths in text generation chat assistants and creative writing](../images/decoder-models/1785846782458-177584718.png)

*This is exactly where decoder models shine: any task that requires producing new open-ended text.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A prompt passes through a stack of decoder layers with causal masked self-attention. The head predicts the next token which is appended and the loop continues until the answer is complete.

![A prompt passing through a decoder stack with causal masked self attention generating tokens autoregressively](../images/decoder-models/1785846787563-252479110.png)

*This end-to-end view is exactly how decoder models fit within the broader foundation models landscape covered throughout this module.*

### 5.2 Component interaction

- The next lesson covers the attention mechanism in detail which is the operation the causal mask is applied to.
- This builds on encoder-models from the previous lesson as the other main architecture.
- It also builds on decoder-only-models and gpt and next-token-prediction from the Deep Learning Fundamentals part of this course.

### 5.3 Scalability considerations

Generation cost grows with output length since each token needs a forward pass. The KV cache avoids recomputing earlier tokens but it uses GPU memory that grows with context length and batch size. Serving engines such as vLLM manage this memory carefully to serve many users at once.

### 5.4 Where it fits in production

Production systems use decoders for chat and summarisation and drafting and code generation and tool calling agents. They are often paired with encoders for retrieval and routing.

---

## 6. Examples

### 6.1 Beginner example

Load a small instruct model such as a Qwen or Llama model with around 1 billion parameters through the Transformers pipeline and ask it to complete a sentence. Change the temperature and see how the output changes.

### 6.2 Intermediate example

Fine-tune the same small model with LoRA on 1,000 question and answer pairs from your course notes using TRL SFTTrainer. Compare its answers with the original model on 20 held out questions.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A support assistant runs a fine-tuned decoder behind a serving engine with streaming. Users see the first words in under a second while the rest of the reply streams in. The KV cache and continuous batching let one GPU serve many chats at once.

---

## 7. Code Implementation

### 7.1 Complete implementation

The runnable example below builds a tiny GPT-2 style decoder from a config with no download. It runs the same test as the encoder lesson and then writes a manual greedy generation loop and checks it against the built in generate method.

```python
import torch
from transformers import GPT2Config, GPT2LMHeadModel

torch.manual_seed(0)
config = GPT2Config(
    vocab_size=1000, n_embd=64, n_layer=2, n_head=4,
    n_positions=64, bos_token_id=0, eos_token_id=0,
)
model = GPT2LMHeadModel(config).eval()

sentence_a = torch.tensor([[11, 12, 13, 14, 15]])
sentence_b = torch.tensor([[11, 12, 13, 14, 99]])

with torch.no_grad():
    out_a = model(sentence_a, output_hidden_states=True)
    out_b = model(sentence_b, output_hidden_states=True)

first_word_a = out_a.hidden_states[-1][0, 0]
first_word_b = out_b.hidden_states[-1][0, 0]
print("Logits shape:", tuple(out_a.logits.shape))
print("Changing the LAST word changed the FIRST word's vector:",
      not torch.allclose(first_word_a, first_word_b, atol=1e-6))

tokens = sentence_a
with torch.no_grad():
    for step in range(3):
        next_id = model(tokens).logits[0, -1].argmax()
        tokens = torch.cat([tokens, next_id.view(1, 1)], dim=1)
        print(f"step {step + 1}: sequence length {tokens.shape[1]}")

with torch.no_grad():
    builtin = model.generate(sentence_a, max_new_tokens=3, do_sample=False, pad_token_id=0)
print("Manual loop matches generate():", torch.equal(tokens, builtin))
```

```text
Logits shape: (1, 5, 1000)
Changing the LAST word changed the FIRST word's vector: False
step 1: sequence length 6
step 2: sequence length 7
step 3: sequence length 8
Manual loop matches generate(): True
```

### 7.2 Code explanation

- GPT2Config builds a 2 layer decoder with a 1,000 token vocabulary. Weights are random so the generated ids are meaningless but the mechanics are exactly those of a real model.
- The logits have shape 1 by 5 by 1,000: one score for every vocabulary token at every position. Training uses all positions at once.
- Changing the last token leaves the first token's vector unchanged because of the causal mask. In the encoder lesson the same test returned True.
- The loop takes the logits at the last position and picks the highest scoring token and appends it. That is greedy decoding.
- model.generate with do_sample=False does the same greedy decoding and also uses the KV cache so the results match.

### 7.3 Best coding practices

- Set max_new_tokens on every generate call so a reply cannot run forever.
- Use the tokenizer chat template of an instruct model so prompts match the format it was fine-tuned on.
- Use greedy or low temperature for extraction and code and higher temperature only where variety helps.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers for loading decoders such as Llama and Qwen and Gemma and Mistral and Phi with generate.
- TRL and PEFT for SFT and DPO and LoRA on decoder models.

### 8.2 Frameworks

Serving engines such as vLLM and Hugging Face Text Generation Inference and llama.cpp handle batching and KV cache memory and streaming for decoder models.

### 8.3 Tools

Generation settings such as temperature and top_p and repetition_penalty and max_new_tokens are passed to generate or to the serving engine and control the style and length of output.

### 8.4 When to use each

| Need | Better choice |
|---|---|
| Write or summarise or chat | Decoder |
| New task with no labelled data | Decoder with a prompt |
| Lakhs of fixed label classifications a day | Fine-tuned encoder |
| Search embeddings | Encoder based embedding model |
| Tool calling agent | Decoder |

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Natural fit for open ended generation and chat.
- Can handle many tasks through prompting without task specific heads.
- One architecture scales from small on device models to the largest LLMs.

### 9.2 Drawbacks

- Generation is sequential so long outputs take longer.
- Output length is limited by the context window and KV cache memory.
- Each position sees only earlier context which can be less efficient than an encoder for pure classification.
- Outputs can be fluent but wrong so they need evaluation and guardrails.

### 9.3 Trade-offs

Decoders trade the full two sided view of an encoder for the ability to generate any kind of text. Large decoders recover much of the understanding gap through scale which is why they also do well at classification when prompted.

### 9.4 Common mistakes

- Forgetting max_new_tokens and getting very long or endless replies.
- Fine-tuning a base model with chat formatted data but no chat template.
- Using a large decoder for a high volume fixed label task that a small encoder would do faster.
- Ignoring the context window and silently losing the start of long conversations.

---

## 10. Best Practices

### 10.1 Industry standards

The usual pattern is an instruct decoder fine-tuned with LoRA on prompt and response pairs and served with a dedicated engine that supports batching and streaming.

### 10.2 Optimization techniques

Use the KV cache and continuous batching in serving and stream tokens to users. Speculative decoding where a small model drafts tokens for the large one to check can speed up generation further.

### 10.3 Performance recommendations

Pick the smallest model that meets your quality bar. Halving the parameter count roughly halves memory and speeds up each generation step.

---

## 11. Real Company Usage

### 11.1 Google

Google's Gemma open models are decoder only transformers and the Gemini technical reports describe models built on transformer decoders.

### 11.2 OpenAI

OpenAI's papers from GPT-1 to GPT-3 describe decoder only transformers trained on next token prediction which set the pattern for today's chat models.

### 11.3 Meta

Meta's Llama models are decoder only transformers released with open weights and are among the most fine-tuned base models on the Hugging Face Hub.

### 11.4 Mistral AI

Mistral AI's Mistral 7B released in 2023 is a decoder only model that used grouped query attention and sliding window attention to make generation faster and cheaper.

### 11.5 Amazon

Amazon Bedrock hosts many decoder based LLMs from different providers such as Meta Llama and Mistral and Anthropic Claude behind one API.

### 11.6 Microsoft

Microsoft's Phi family of small language models are decoder only transformers designed to run on limited hardware including laptops and phones.

### 11.7 Production architecture

A typical production system serves a fine-tuned decoder through a serving engine with streaming and a token limit and output filters and uses encoders for retrieval and routing around it.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Extend the code example into a small generation playground using a real small model.

### 12.2 Step-by-step implementation

1. Load a small instruct model such as Qwen2.5-0.5B-Instruct with AutoModelForCausalLM and its tokenizer.
2. Format a prompt with tokenizer.apply_chat_template.
3. Generate with greedy decoding and with temperature 0.7 and top_p 0.9 and compare the outputs.
4. Measure time to first token and tokens per second with and without use_cache.

### 12.3 Production-ready approach

A production ready approach serves the model with an engine such as vLLM and sets sensible defaults for max tokens and temperature and logs latency for every request.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is repetition where the model loops on the same phrase. Switch from greedy decoding to sampling with a moderate temperature or add a repetition penalty and check that the fine-tuning data does not contain repeated text.

### 13.2 Debugging techniques

When generation quality drops check the prompt format first. A missing or wrong chat template is one of the most common causes of poor output from a fine-tuned model.

### 13.3 Monitoring

Track time to first token and tokens per second and output length and GPU memory use since all of them change with traffic and prompt length.

### 13.4 Logging

Log the prompt and output and generation settings and model version for each request so issues can be reproduced.

### 13.5 Security

Filter generated text before showing it to users and guard against prompt injection when the model reads untrusted text such as web pages or emails.

### 13.6 Cost optimization

Use prefix caching for shared system prompts and keep max_new_tokens tight. Output tokens are usually the most expensive part of a request on hosted APIs.

---

## 14. Summary

### 14.1 Key takeaways

- Decoder models use a causal mask so each position sees only earlier tokens.
- They are pretrained on next token prediction and generate text one token at a time.
- Almost all chat LLMs are decoders and most LLM fine-tuning targets them.

### 14.2 Important points to remember

- Set max_new_tokens and use the right chat template.
- The KV cache and serving engines make generation practical at scale.
- The next lesson covers the attention mechanism.

### 14.3 Quick revision

Decoder models apply a causal mask so they see only earlier tokens and generate text one token at a time. They power nearly every chat LLM and are the main target of LLM fine-tuning. The next lesson covers the attention mechanism.

