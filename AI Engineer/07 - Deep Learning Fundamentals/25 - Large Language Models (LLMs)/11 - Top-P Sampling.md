# Top-P Sampling

*AI Engineer › Deep Learning Fundamentals › Large Language Models (LLMs)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/top-p-sampling

The previous lesson covered top-k sampling keeping a fixed number of top tokens. This lesson covers top-p sampling that keeps a flexible set of tokens based on their combined total probability instead.

![All possible next tokens narrowed to the smallest set whose combined probability passes p with one chosen from that set](../images/top-p-sampling/1785844130550-184256109.png)

*This is exactly what top-p sampling does: it limits choices to a dynamically sized set covering a target amount of probability.*

---

## 1. Introduction

### 1.1 What is it?

Top-p sampling also called nucleus sampling sorts the next tokens by probability and keeps the smallest group whose probabilities add up to at least p. That group is called the nucleus. The kept probabilities are renormalised to sum to 1 and one token is sampled from them. With p = 0.9 the nucleus might be one token at one position and two thousand tokens at the next.

### 1.2 Why does it exist?

A fixed k from the previous lesson does not adapt. When the model is sure k still lets weak tokens in and when the model is unsure k cuts away good ones. Holtzman and colleagues introduced nucleus sampling in the 2019 paper The Curious Case of Neural Text Degeneration to fix this by letting the cut off follow the shape of the distribution.

### 1.3 Why should you learn it?

top_p is offered by nearly every hosted LLM API including OpenAI Gemini Anthropic and Bedrock and by every open serving engine. Many open model checkpoints ship with a default such as top_p 0.9. Knowing how it interacts with temperature and top-k helps you read and tune these defaults.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Choosing enough top restaurant options to cover most of the good choices in an area works better than always picking exactly five since sometimes there are only two truly great options and other times there are ten. Top-p sampling adapts the same way adjusting how many tokens it considers based on the situation.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team notices that top-k sampling with a fixed k sometimes includes weak candidates when the model is very confident and sometimes excludes good candidates when the model is uncertain. Top-p sampling solves this by adapting its candidate set to each specific situation.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without an adaptive approach like top-p sampling a fixed candidate count could be too narrow in uncertain situations or too broad in confident ones.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Top-p sampling | Keeping the smallest set of top tokens whose probabilities add up to at least p |
| P | The cumulative probability threshold between 0 and 1 |
| Nucleus | The kept set of tokens. Its size changes from step to step |
| Nucleus sampling | Another common name for top-p sampling |
| Cumulative probability | The running total of probabilities after sorting tokens from most to least likely |

### 3.2 Fundamental principles

Sort tokens by probability. Add them one by one and keep a running total. Stop as soon as the total reaches p. Everything after that point is removed. Sample from what is left after renormalising. A smaller p gives a smaller and safer nucleus and p = 1 keeps every token which is plain sampling.

![Tokens sorting by score being added until their combined probability reaches p and sampling happening randomly from this flexible set](../images/top-p-sampling/1785775732902-764510143.png)

*This flexible probability-based cutoff is exactly what distinguishes top-p sampling from the fixed count used by top-k sampling covered in the previous lesson.*

### 3.3 Important components

- The probability threshold p controlling how much combined probability the candidate set must cover.
- A sorted list of tokens by score needed to determine which ones to include.
- The resulting flexible candidate set that can vary in size depending on the situation.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Compute probability scores for every token in the vocabulary.
> - Sort these tokens from highest to lowest probability.
> - Add tokens one at a time until their combined probability reaches the threshold p.
> - Sample randomly from this resulting flexible set of tokens.

### 4.2 Internal processing

When the model is very confident few tokens are needed to reach p. When the model is very uncertain many tokens are needed to reach p. Top-p adapts automatically to both situations.

![The model being very confident needing few tokens to reach p and the model being very uncertain needing many tokens to reach p with top-p adapting automatically](../images/top-p-sampling/1785775734236-803780283.png)

*This automatic adaptation is exactly the advantage top-p sampling has over the fixed k value used by top-k sampling.*

### 4.3 Data flow

Logits come out of the model. Temperature scales them. In Hugging Face Transformers top-k runs next and then top-p computes cumulative probabilities and masks the tail. Softmax renormalises and one token is sampled. Because temperature runs first a higher temperature flattens the distribution and so makes the nucleus larger for the same p.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covered sampling flexibly based on total probability. The next lesson covers beam search exploring several possible sequences at once instead of sampling one token at a time.

![This lesson covering sampling flexibly based on total probability and the next lesson covering beam search exploring several possible sequences at once](../images/top-p-sampling/1785775735590-65020456.png)

*Beam search covered next takes a fundamentally different approach from all the sampling methods covered so far in this module.*

### 5.2 Component interaction

- Top-p replaces the fixed count of top-k from the previous lesson with a probability budget. The two can be combined and then a token must pass both filters.
- Temperature from an earlier lesson changes the distribution before the cut so it also changes the nucleus size.
- Beam search in the next lesson does not sample at all. It searches for the highest scoring whole sequence instead.

### 5.3 Scalability considerations

Top-p sampling requires sorting token scores at each generation step similar to top-k sampling adding only minor extra computation.

### 5.4 Where it fits in production

Hosted APIs expose top_p next to temperature and most default it to 1 which means no filtering. OpenAI and Anthropic suggest adjusting either temperature or top_p and not both. Open model checkpoints often ship a sampling default such as temperature 0.6 with top_p 0.9 for Llama 3 instruct models.

---

## 6. Examples

### 6.1 Beginner example

Use the same confident and uncertain distributions from the top-k lesson. With p = 0.9 the nucleus adapts to each one.

```python
import numpy as np

def top_p_filter(probs, p):
    order = np.argsort(probs)[::-1]
    cumulative = np.cumsum(probs[order])
    cutoff = np.searchsorted(cumulative, p) + 1
    keep = order[:cutoff]
    filtered = np.zeros_like(probs)
    filtered[keep] = probs[keep]
    return filtered / filtered.sum(), cutoff

confident = np.array([0.90, 0.04, 0.02, 0.01, 0.01, 0.01, 0.005, 0.005])
uncertain = np.array([0.14, 0.13, 0.13, 0.12, 0.12, 0.12, 0.12, 0.12])

for name, probs in [("confident", confident), ("uncertain", uncertain)]:
    filtered, kept = top_p_filter(probs, 0.9)
    print(f"{name}: top_p=0.9 keeps {kept} of {len(probs)} tokens ->", filtered.round(3).tolist())
```

```text
confident: top_p=0.9 keeps 1 of 8 tokens -> [1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
uncertain: top_p=0.9 keeps 8 of 8 tokens -> [0.14, 0.13, 0.13, 0.12, 0.12, 0.12, 0.12, 0.12]
```

In the confident case the top token alone already has 0.90 so nothing else is allowed. In the uncertain case the first seven tokens add up to only 0.88 so all eight are kept. A fixed k = 3 would have let a weak token in for the first case and thrown away most of the probability in the second.

### 6.2 Intermediate example

Real models swing between these two extremes from one token to the next. This example asks GPT-2 how many tokens top_p = 0.9 keeps after two prompts and then generates text with nucleus sampling.

```python
import torch
from transformers import AutoModelForCausalLM, AutoTokenizer

tokenizer = AutoTokenizer.from_pretrained("gpt2")
model = AutoModelForCausalLM.from_pretrained("gpt2")

def tokens_needed(prompt, p=0.9):
    inputs = tokenizer(prompt, return_tensors="pt")
    with torch.no_grad():
        logits = model(**inputs).logits[0, -1]
    sorted_probs = torch.sort(torch.softmax(logits, dim=-1), descending=True).values
    return int((sorted_probs.cumsum(0) < p).sum()) + 1

for prompt in ["The United States of", "My favourite food is"]:
    print(f"{prompt!r}: top_p=0.9 keeps {tokens_needed(prompt)} of {len(tokenizer)} tokens")

inputs = tokenizer("The scientist discovered", return_tensors="pt")
torch.manual_seed(7)
output_ids = model.generate(
    **inputs,
    max_new_tokens=20,
    do_sample=True,
    top_p=0.9,
    top_k=0,
    temperature=0.8,
    pad_token_id=tokenizer.eos_token_id,
)
print(tokenizer.decode(output_ids[0], skip_special_tokens=True))
```

One run printed the following. The counts are fixed for a given model while the sampled sentence will differ across versions and hardware.

```text
'The United States of': top_p=0.9 keeps 1 of 50257 tokens
'My favourite food is': top_p=0.9 keeps 1913 of 50257 tokens
The scientist discovered that when some water is heated to 200 degrees Fahrenheit, carbon dioxide is released from the surface of the
```

After The United States of the model is almost sure the next token is America so the nucleus is a single token. After My favourite food is the model is unsure and needs 1913 tokens to cover 90 percent. No single k could handle both positions well.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Meta's Llama 3 instruct checkpoints ship a generation_config.json with sampling on temperature 0.6 and top_p 0.9. When you load them with Transformers or serve them with an engine that reads this file you get nucleus sampling by default without writing any extra code.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is top-p written from scratch on logits with PyTorch and checked against the TopPLogitsWarper class that Transformers uses inside generate.

```python
import torch
from transformers.generation import TopPLogitsWarper

def top_p_logits(logits, p):
    sorted_logits, sorted_idx = torch.sort(logits, descending=True)
    sorted_probs = torch.softmax(sorted_logits, dim=-1)
    mass_before = sorted_probs.cumsum(dim=-1) - sorted_probs
    remove_sorted = mass_before >= p
    remove = remove_sorted.scatter(-1, sorted_idx, remove_sorted)
    return logits.masked_fill(remove, float("-inf"))

torch.manual_seed(0)
logits = torch.randn(1, 10) * 2

mine = top_p_logits(logits, 0.8)
library = TopPLogitsWarper(top_p=0.8)(None, logits)
kept = torch.isfinite(mine).nonzero()[:, 1].tolist()

print("kept by mine:", kept)
print("kept by Transformers:", torch.isfinite(library).nonzero()[:, 1].tolist())
probs = torch.softmax(logits, dim=-1)[0]
print("original probs of kept:", [round(probs[i].item(), 3) for i in kept])
```

```text
kept by mine: [0, 7]
kept by Transformers: [0, 7]
original probs of kept: [0.643, 0.158]
```

### 7.2 Code explanation

- torch.sort orders the logits from highest to lowest and softmax turns them into probabilities.
- mass_before is the total probability of all tokens ranked above the current one. A token is removed only if that total already reached p so the token that crosses p is still kept.
- scatter puts the remove flags back in the original vocabulary order and masked_fill sets removed logits to minus infinity.
- Here the two kept tokens hold 0.643 and 0.158 which together pass 0.8 so the nucleus is just two tokens out of ten.
- In generate top_p only works with do_sample=True. The GPT-2 example sets top_k=0 so the default top_k=50 does not cut the nucleus first.

### 7.3 Best coding practices

- Start with top_p between 0.9 and 0.95 for chat and creative text and lower it for more focused output.
- Change temperature or top_p first and not both at once so you can tell which one caused a difference.
- Remember that Transformers also applies top_k=50 by default which can make the nucleus smaller than you expect.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers exposes top_p in generate and in GenerationConfig and also offers min_p as a newer alternative.
- vLLM takes top_p in SamplingParams.
- llama.cpp and Ollama expose top_p for local models.
- The OpenAI Anthropic Gemini and Bedrock APIs all accept top_p.

### 8.2 Frameworks

Serving engines such as vLLM Text Generation Inference and llama.cpp implement top-p with a sort and a cumulative sum over the logits on the same device as the model.

### 8.3 Tools

The most useful check is the one in the intermediate example. Print how many tokens the nucleus holds at several positions of real prompts from your application to see whether p is too tight or too loose.

### 8.4 When to use each

Use top-p when the model's confidence changes a lot from token to token which is true for most open ended text. Use top-k when you want a hard upper limit on candidates. Many open source setups use both such as top_k 40 and top_p 0.9 in llama.cpp.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Adapts automatically to how confident or uncertain the model is at each step.
- Tends to produce more consistently high-quality output than a fixed candidate count.

### 9.2 Drawbacks

- When the model is very unsure the nucleus can hold thousands of tokens so some poor tokens still get through.
- Its effect depends on temperature so the same p behaves differently at different temperatures.
- The best p still has to be tested for each task.

### 9.3 Trade-offs

Top-p sampling adapts more naturally than top-k sampling but both still require tuning to match a specific application's needs.

### 9.4 Common mistakes

- Setting p very low such as 0.3 for a creative task which makes the text repetitive.
- Setting p to 1 and expecting any filtering.
- Tuning temperature and top_p together blindly so neither effect is clear.
- Forgetting do_sample=True in Transformers so top_p is ignored.

---

## 10. Best Practices

### 10.1 Industry standards

A common starting point is top_p between 0.9 and 0.95 with temperature between 0.6 and 1. OpenAI and Anthropic recommend changing temperature or top_p but generally not both.

### 10.2 Optimization techniques

Test several p values on representative prompts to find a good balance between reliability and variety for a specific task.

### 10.3 Performance recommendations

Top-p needs a sort over the whole vocabulary at each step which is small next to the model's forward pass. If you also set top_k the sort runs on far fewer tokens.

---

## 11. Real Company Usage

### 11.1 Google

The Gemini API accepts topP inside generationConfig together with temperature and topK.

### 11.2 OpenAI

The OpenAI API accepts top_p with a default of 1 and its reference suggests altering either top_p or temperature but not both.

### 11.3 Meta

Meta's Llama 3 instruct checkpoints default to top_p 0.9 with temperature 0.6 in their generation config.

### 11.4 Anthropic

Anthropic's Messages API accepts top_p and recommends adjusting either temperature or top_p and not both. Some newer Claude models reject requests that set both.

### 11.5 Amazon

Amazon Bedrock includes topP in the common inference configuration of its Converse API so it works the same way across the model families it hosts.

### 11.6 Microsoft

Azure OpenAI exposes the same top_p parameter as the OpenAI API.

### 11.7 Production architecture

A typical production setup keeps temperature top_p and sometimes top_k together in one versioned generation config per feature and changes them only after an evaluation run.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a tool that compares top-p sampling against top-k sampling on the same set of prompts.

### 12.2 Step-by-step implementation

1. Choose several prompts with varying levels of predictability.
2. Generate text for each prompt using top-p sampling.
3. Generate text for each prompt using top-k sampling.
4. Compare how candidate set sizes and output quality differ between the two approaches.

### 12.3 Production-ready approach

A production-ready approach tests both top-p and top-k sampling on representative data choosing whichever combination best serves the target application.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is setting top_p in Transformers and getting less variety than expected because the hidden default top_k=50 also applies. Another is a provider rejecting a request because both temperature and top_p were set for a model that allows only one.

### 13.2 Debugging techniques

If output feels too repetitive try increasing p or checking whether top-p filtering is too aggressive for the task.

### 13.3 Monitoring

Monitor output diversity and quality in production adjusting p if user feedback suggests output feels too narrow or too erratic.

### 13.4 Logging

Log the p value used for each generation request aiding future debugging and tuning.

### 13.5 Security

Even with top-p filtering validate generated content in sensitive applications since some unpredictability still remains.

### 13.6 Cost optimization

Top-p filtering adds minimal extra compute cost making it a cheap and effective way to improve generation reliability.

---

## 14. Summary

### 14.1 Key takeaways

- Top-p sampling keeps just enough top tokens for their combined probability to reach a threshold p.
- It adapts automatically to how confident or uncertain the model is at each step.
- It is widely used as a default generation setting in modern language models.

### 14.2 Important points to remember

- The nucleus is the smallest set of tokens whose probabilities add up to at least p.
- p = 1 means no filtering and smaller p means a tighter nucleus.
- Temperature runs before the cut so it changes the nucleus size.
- The next lesson covers beam search which searches for a high scoring sequence instead of sampling.

### 14.3 Quick revision

Top-p sampling keeps just enough top tokens to reach a combined probability threshold adapting automatically to how confident the model is at each step. The next lesson covers beam search a very different approach that explores several possible sequences at once rather than sampling one token at a time.

