# How LLMs Process Prompts

*AI Engineer › Prompting & APIs › Introduction to Prompt Engineering* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/how-llms-process-prompts

The previous lesson covered why prompt engineering matters. To write genuinely effective prompts it helps to understand what actually happens inside a model when it receives one. This lesson covers how LLMs process prompts from raw text to generated response.

![Prompt text tokenized embedded and run through transformer layers resulting in the next token predicted one at a time](../images/how-llms-process-prompts/1785876853517-775919025.png)

*This is exactly the internal process this lesson covers: how a language model turns raw prompt text into a generated response one predicted token at a time.*

---

## 1. Introduction

### 1.1 What is it?

This lesson follows a prompt through a language model from the moment it arrives to the moment the answer is finished. The prompt is split into tokens. Each token becomes an embedding vector. Transformer layers let every token look at the tokens before it through attention. An output layer turns the result into a probability for every token in the vocabulary. One token is picked added to the input and the whole loop repeats until the model emits a stop token or hits the output limit.

### 1.2 Why does it exist?

This explanation exists because knowing what a model actually does with a prompt helps explain why certain prompt structures work better than others.

### 1.3 Why should you learn it?

Understanding this process demystifies model behavior making it easier to reason about why a prompt succeeds or fails rather than treating the model as a total black box.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A person reading a sentence out loud word by word and predicting what word likely comes next based on everything read so far is a rough analogy for how a language model processes and generates text.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A developer was confused why a model sometimes ignored instructions at the top of a very long prompt and why the API sometimes rejected the request outright. Learning that everything is counted in tokens and that each model has a fixed context window explained both problems and how to work around them.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Tokens and tokenization context windows and prompt anatomy all covered elsewhere in this module build directly on the processing steps introduced here.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Token | A small chunk of text like a word or part of a word that a model processes as one unit |
| Embedding | A vector of numbers that represents a token and that the model can compute with |
| Attention | The mechanism that lets each token take information from the earlier tokens in the prompt |
| Logits and probabilities | The raw score the model gives every token in its vocabulary which softmax turns into probabilities that add up to 1 |
| Next token prediction | The model's core task: producing a probability for every possible next token given everything before it. The token actually used is then chosen from those probabilities |
| Decoding | The rule for choosing the next token such as always taking the most likely one (greedy) or sampling with a temperature |

### 3.2 Fundamental principles

A human reading a sentence understands whole sentences and meaning directly. A model instead breaks text into tokens and predicts the next token one token at a time.

![Human reading understanding whole sentences and meaning directly compared with model processing breaking text into tokens and predicting next token by next token](../images/how-llms-process-prompts/1785876855430-116952149.png)

*This comparison highlights exactly how differently a model actually processes text compared to how a human reads it.*

### 3.3 Important components

- Tokenization covered in the next lesson the first step turning text into model readable units.
- Context windows covered later in this module the limit on how many tokens the prompt and the answer together can use.
- Transformer layers and attention covered in the Deep Learning Fundamentals category doing the actual computation between input and output.
- Decoding settings such as temperature covered in the API modules of this category deciding how the next token is picked from the probabilities.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Prompt text gets split into tokens.
> - Tokens get converted into numeric embeddings.
> - Embeddings pass through many transformer layers.
> - The model predicts the next token repeated until done.

### 4.2 Internal processing

Two details explain a lot of model behaviour. First the model is causal: each token can only attend to tokens before it so the meaning of each token is built only from the text before it. This is one reason provider guides suggest putting a long document first and your question after it. Second the prompt and the answer are handled differently. All prompt tokens are processed together in one parallel pass called prefill. The answer is produced one token per step called decode and each new token is appended and fed back in. Real systems keep a key value cache so earlier tokens are not recomputed on every step. This is why a long answer usually takes far more time than a long prompt and why the model cannot go back and edit a word it already produced.

![Prompt text split into tokens tokens converted into embeddings embeddings passing through transformer layers model predicting the next token repeatedly](../images/how-llms-process-prompts/1785876857115-565894997.png)

*This flow is exactly the internal pipeline every prompt goes through from raw text to a fully generated response.*

### 4.3 Data flow

Data moves through four stages: text to token ids then ids to embedding vectors then vectors through dozens of attention layers and finally the last position's vector to a probability for every vocabulary token. Chat models add one step at the front. The list of system and user messages you send through an API is first turned into a single long string with special marker tokens by a chat template so the model still only ever sees one sequence of tokens. The second code example shows a real chat template.

![Stages inside processing a prompt including tokenization embedding and attention across layers and next token prediction repeated](../images/how-llms-process-prompts/1785876858880-898521831.png)

*Seeing these stages together is exactly what makes the black box of a language model feel more understandable and predictable.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A user sends a prompt through a tokenizer then transformer layers then an output head. Token probabilities get produced and text gets generated one token at a time.

![A user sending a prompt through a tokenizer transformer layers and an output head token probabilities produced text generated one token at a time](../images/how-llms-process-prompts/1785876860366-357532165.png)

*This end-to-end view is exactly the path every prompt travels internally before a response reaches the user.*

### 5.2 Component interaction

- The next lesson covers tokens and tokenization the specific first step covered in depth.
- This connects directly to context windows covered later in this module since token count directly determines how much fits in that window.
- It also connects to why prompt engineering matters covered in the previous lesson since understanding this process explains why prompt structure has such an impact.

### 5.3 Scalability considerations

Longer prompts mean more tokens through every layer which raises compute cost and the time before the first answer token appears. Output tokens are slower still because they are generated one at a time which is why APIs usually charge more per output token than per input token. Attention cost also grows faster than linearly with sequence length which is one reason context windows have limits.

### 5.4 Where it fits in production

Every single API call to a language model runs through this exact process making it the foundation everything else in this category builds on.

---

## 6. Examples

### 6.1 Beginner example

Ask a small base model to complete "The capital of France is". You might expect "Paris" but the first code example shows GPT-2 gives " the" a higher probability. The model is not looking up a fact. It is scoring which token usually follows this text and well written prompts work by making the token you want the most likely one.

### 6.2 Intermediate example

Send a list of chat messages to an instruction tuned model and look at what it actually receives. The second code example prints the chat template output where each message is wrapped in special tokens like  and the prompt ends with an open assistant turn. This explains why the system prompt and the message order matter: they are all just positions in one token sequence.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> An engineering team debugging unexpectedly high API costs traces the issue to prompts including far more tokens than necessary and trims them after understanding how token count drives cost.

---

## 7. Code Implementation

### 7.1 Complete implementation

The first script runs the whole pipeline on a real model. It uses GPT-2 through Hugging Face transformers (pip install transformers torch and the first run downloads about 500 MB). It prints the tokens the top five next token probabilities and then a short greedy continuation built one token at a time.

```python
import torch
from transformers import AutoModelForCausalLM, AutoTokenizer

tokenizer = AutoTokenizer.from_pretrained("gpt2")
model = AutoModelForCausalLM.from_pretrained("gpt2")
model.eval()

prompt = "The capital of France is"
input_ids = tokenizer(prompt, return_tensors="pt").input_ids
print("Token ids:", input_ids[0].tolist())
print("Tokens:", tokenizer.convert_ids_to_tokens(input_ids[0]))

with torch.no_grad():
    logits = model(input_ids).logits

probs = torch.softmax(logits[0, -1], dim=-1)
top = torch.topk(probs, k=5)
print("Top 5 next tokens:")
for p, token_id in zip(top.values, top.indices):
    print(f"  {tokenizer.decode(int(token_id))!r}: {p.item():.3f}")

for _ in range(5):
    with torch.no_grad():
        next_id = model(input_ids).logits[0, -1].argmax()
    input_ids = torch.cat([input_ids, next_id.view(1, 1)], dim=1)
print("Greedy continuation:", tokenizer.decode(input_ids[0]))
```

Running it prints (after the model loading messages):

```text
Token ids: [464, 3139, 286, 4881, 318]
Tokens: ['The', 'Ġcapital', 'Ġof', 'ĠFrance', 'Ġis']
Top 5 next tokens:
  ' the': 0.085
  ' now': 0.048
  ' a': 0.046
  ' France': 0.032
  ' Paris': 0.032
Greedy continuation: The capital of France is the capital of the French
```

The second script shows how a chat style prompt is turned into one sequence before the model sees it using the chat template of the small open Qwen2.5 0.5B Instruct model (only its tokenizer files are downloaded).

```python
from transformers import AutoTokenizer

tokenizer = AutoTokenizer.from_pretrained("Qwen/Qwen2.5-0.5B-Instruct")

messages = [
    {"role": "system", "content": "You are a concise tutor."},
    {"role": "user", "content": "What is a token?"},
]
text = tokenizer.apply_chat_template(messages, tokenize=False, add_generation_prompt=True)
print(text)
print("Total tokens:", len(tokenizer(text).input_ids))
```

Running it prints:

```text
<|im_start|>system
You are a concise tutor.<|im_end|>
<|im_start|>user
What is a token?<|im_end|>
<|im_start|>assistant

Total tokens: 24
```

### 7.2 Code explanation

- The tokenizer turns the prompt into 5 token ids. The Ġ symbol is how GPT-2 marks a token that starts with a space.
- model(input_ids).logits has one row of scores per position. Only the last row predicts the next token and softmax turns it into probabilities.
- Paris gets only about 3 percent because GPT-2 is a small base model that continues text. It was never trained to answer questions which is exactly the gap instruction tuning and good prompts close.
- The greedy loop appends the most likely token and runs again which is the decode step from section 4.2. Real libraries use model.generate with a key value cache instead of recomputing everything.
- apply_chat_template shows that roles are just special tokens in the text and add_generation_prompt leaves the assistant turn open so the model's next tokens become the reply.

### 7.3 Best coding practices

- Use a real tokenizer library when you need accurate token counts since simple space-splitting undercounts actual tokens.
- Check token counts before sending long prompts to avoid unexpected truncation or cost.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- tiktoken OpenAI's tokenizer library for accurately counting tokens before sending a prompt.
- Hugging Face transformers used in the code above for loading open models their tokenizers and chat templates.

### 8.2 Frameworks

Most LLM SDKs covered later in this category handle tokenization internally but expose token counts for cost and limit tracking.

### 8.3 Tools

Token counting utilities and playgrounds provided by model vendors help visualize exactly how a prompt gets split into tokens.

### 8.4 When to use each

Use a model-specific tokenizer library whenever you need an accurate token count since different models tokenize text differently.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Understanding this process makes model behavior far more predictable and debuggable.
- It explains directly why prompt length affects both cost and the risk of hitting context limits.

### 9.2 Drawbacks

- The internal details like attention across many layers remain complex and not fully intuitive even with a conceptual understanding.
- Different models tokenize and process text somewhat differently so intuition from one model does not always transfer perfectly.

### 9.3 Trade-offs

A conceptual understanding trades deep mathematical precision for practical intuition that is genuinely useful when writing and debugging prompts.

### 9.4 Common mistakes

- Assuming word count and token count are the same thing when they often differ meaningfully.
- Ignoring context window limits until a prompt unexpectedly gets truncated or rejected.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice checks token counts programmatically before sending prompts rather than guessing based on character or word count.

### 10.2 Optimization techniques

Trim unnecessary text from prompts since every extra token adds to both processing cost and context window usage.

### 10.3 Performance recommendations

Keep an eye on token counts as prompts grow more complex since this directly affects latency and cost at scale.

---

## 11. Real Company Usage

### 11.1 OpenAI

OpenAI publishes the tiktoken library so developers can count tokens exactly the way its models do and its API returns input and output token counts with every response.

### 11.2 Anthropic

Anthropic's API offers a token counting endpoint so developers can measure a prompt before sending it and every response reports input and output token usage.

### 11.3 Google

Google's Gemini API has a count tokens method and its documentation explains how text images and other inputs are converted into tokens.

### 11.4 Meta and Hugging Face

Meta's Llama models ship with their tokenizer and chat template and Hugging Face transformers exposes apply_chat_template so anyone can see exactly what sequence an open model receives.

### 11.5 Production architecture

A typical production architecture includes a token counting step before sending a prompt catching potential context limit issues early.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool that estimates token counts for different prompts and flags any that would likely exceed a given context window limit.

### 12.2 Step-by-step implementation

1. Write a few prompts of varying length.
2. Estimate or count tokens for each.
3. Set a sample context window limit.
4. Flag any prompts that would exceed it.

### 12.3 Production-ready approach

A production-ready approach uses an accurate model-specific tokenizer to check token counts before every request avoiding unexpected truncation.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is assuming a long prompt was fully read. Hosted APIs usually reject a request that exceeds the context window with an error while some frameworks and local servers silently drop the oldest text to make it fit which produces a confusing answer that ignores early instructions.

### 13.2 Debugging techniques

When a response seems to ignore part of a long prompt check the actual token count against the model's context window limit first.

### 13.3 Monitoring

Monitor average and peak token counts across requests since growth here directly signals rising cost and latency.

### 13.4 Logging

Log token counts alongside each request making it easy to spot when prompts are growing unexpectedly large.

### 13.5 Security

Be aware that extremely long unchecked user input can be used to intentionally exhaust a context window or inflate costs.

### 13.6 Cost optimization

Since cost scales directly with token count trimming unnecessary prompt text is one of the most direct cost optimizations available.

---

## 14. Summary

### 14.1 Key takeaways

- A language model processes a prompt by tokenizing it embedding the tokens running attention layers and producing a probability for every possible next token.
- The answer is built one token at a time with each new token fed back in until a stop token or the output limit.
- Chat messages are flattened into one token sequence by a chat template before the model sees them.
- This explains why prompt length affects cost latency and context limits.

### 14.2 Important points to remember

- Token count not word count is what actually matters for cost and context limits.
- Use a real tokenizer library for accurate counts rather than estimating.
- The next lesson covers tokens and tokenization the specific first step covered in depth.

### 14.3 Quick revision

A language model processes a prompt by tokenizing it converting tokens to embeddings running them through attention layers and producing probabilities for the next token. One token is chosen appended and the loop repeats until the answer ends. The next lesson covers tokens and tokenization the specific first step covered in depth.

