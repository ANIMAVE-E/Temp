# Top-K Sampling

*AI Engineer › Deep Learning Fundamentals › Large Language Models (LLMs)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/top-k-sampling

The previous lesson covered temperature controlling how random sampling is. This lesson covers top-k sampling that limits token choices to only the best few candidates before sampling happens.

![All possible next tokens narrowed down to only the top K most likely ones with one chosen from that smaller set](../images/top-k-sampling/1785844129058-582262349.png)

*This is exactly what top-k sampling does: it limits choices to a fixed number of the most likely tokens before sampling.*

---

## 1. Introduction

### 1.1 What is it?

Top-k sampling is a decoding rule that keeps only the k most probable next tokens throws away every other token then renormalises the kept probabilities so they add up to 1 and samples one token from them. With k = 1 it becomes greedy decoding. With k equal to the vocabulary size it becomes plain sampling.

### 1.2 Why does it exist?

A model's vocabulary has tens of thousands of tokens. Most of them get tiny probabilities but together this long tail can hold a noticeable share of the total probability. Plain sampling therefore picks an odd token every so often and one odd token can derail every word that follows. Cutting the tail to a fixed k stops that from happening.

### 1.3 Why should you learn it?

Top-k is switched on by default in Hugging Face Transformers with k = 50 so you are often using it without knowing. Understanding it explains why generate behaves the way it does and prepares you for top-p in the next lesson which fixes top-k's main weakness.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Choosing a restaurant from only the top five highly rated options nearby feels safer than picking randomly from every restaurant in the city including poorly rated ones. Top-k sampling applies this same idea only considering the strongest few candidate tokens.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team notices their language model occasionally produces a strange out-of-place word due to plain sampling picking a low-probability token. Top-k sampling fixes this by restricting choices to only the most plausible candidates.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without top-k sampling plain random sampling could occasionally select a very unlikely token hurting the overall quality and coherence of generated text.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Top-k sampling | Restricting token selection to only the k highest probability tokens |
| K | The fixed number of top candidate tokens kept before sampling |
| Candidate pool | The set of tokens actually eligible for selection after filtering |
| Long tail | The thousands of low probability tokens that together still hold real probability |
| Renormalise | Divide the kept probabilities by their sum so they add up to 1 again |

### 3.2 Fundamental principles

Starting from the probabilities over the whole vocabulary top-k keeps the k highest ones and sets the rest to zero. In practice libraries work on logits and set the removed logits to minus infinity so that softmax gives those tokens exactly zero probability. Sampling then happens only inside the kept k.

![All tokens in the vocabulary being filtered down to keep only the top k highest scoring tokens then sampling randomly from just these k](../images/top-k-sampling/1785775659256-886905288.png)

*This filtering step keeping only the strongest candidates is exactly what makes top-k sampling more reliable than plain sampling alone.*

### 3.3 Important components

- The value of k controlling exactly how many top candidates remain eligible.
- The filtered candidate pool containing only the top k tokens by score.
- The random sampling step covered in an earlier lesson applied only within this smaller pool.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Compute probability scores for every token in the vocabulary.
> - Sort tokens by score and keep only the top k highest scoring ones.
> - Renormalize these remaining scores so they still sum to a proper probability distribution.
> - Sample randomly from this smaller candidate pool.

### 4.2 Internal processing

Without top-k a very unlikely odd token could get picked by chance. With top-k only strong candidates are considered leading to more reliable coherent output.

![Without top-k a very unlikely odd token could get picked and with top-k only strong candidates are considered leading to more reliable coherent output](../images/top-k-sampling/1785775660637-902827186.png)

*This is exactly the practical benefit top-k sampling provides over plain sampling on its own.*

### 4.3 Data flow

Logits come out of the model. Temperature scales them. The top-k filter keeps the k largest and masks the rest. Softmax renormalises and one token is sampled from the pool. The chosen token is appended to the input and the whole process repeats for the next position.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covered keeping a fixed number of top candidate tokens. The next lesson covers top-p sampling keeping a flexible set based on total probability instead.

![This lesson covering keeping a fixed number of top candidate tokens and the next lesson covering top-p sampling keeping a flexible set based on total probability](../images/top-k-sampling/1785775662044-975414156.png)

*Top-p sampling covered next addresses a specific limitation of the fixed k value used in this lesson.*

### 5.2 Component interaction

- Top-k only decides which tokens are allowed. The sampling step still picks among them at random by probability.
- Temperature from the previous lesson runs before the filter in Hugging Face so it changes the probabilities inside the pool but not which k tokens are kept.
- Top-p sampling in the next lesson filters by cumulative probability instead of a fixed count and the two can be used together.

### 5.3 Scalability considerations

Sorting and filtering tokens for top-k sampling adds a small amount of extra computation though this cost is minor compared to the model's main computation.

### 5.4 Where it fits in production

Open model serving stacks such as Transformers vLLM llama.cpp and Ollama expose top_k. Among hosted APIs Gemini and Anthropic accept top_k while the OpenAI API does not and offers top_p only. Anthropic recommends most users adjust temperature and use top_k only for advanced cases.

---

## 6. Examples

### 6.1 Beginner example

Take six candidate tokens for The cat sat on the with probabilities 0.50 0.20 0.12 0.10 0.05 and 0.03. The code keeps the top k and renormalises.

```python
import numpy as np

tokens = ["mat", "sofa", "floor", "bed", "roof", "moon"]
probs = np.array([0.50, 0.20, 0.12, 0.10, 0.05, 0.03])

def top_k_filter(probs, k):
    keep = np.argsort(probs)[::-1][:k]
    filtered = np.zeros_like(probs)
    filtered[keep] = probs[keep]
    return filtered / filtered.sum()

for k in [1, 3, 6]:
    print(f"k={k}:", dict(zip(tokens, top_k_filter(probs, k).round(3).tolist())))
```

```text
k=1: {'mat': 1.0, 'sofa': 0.0, 'floor': 0.0, 'bed': 0.0, 'roof': 0.0, 'moon': 0.0}
k=3: {'mat': 0.61, 'sofa': 0.244, 'floor': 0.146, 'bed': 0.0, 'roof': 0.0, 'moon': 0.0}
k=6: {'mat': 0.5, 'sofa': 0.2, 'floor': 0.12, 'bed': 0.1, 'roof': 0.05, 'moon': 0.03}
```

With k = 3 the three kept tokens had 0.82 of the probability between them. Dividing each by 0.82 gives 0.61 0.244 and 0.146. With k = 1 only mat is possible which is greedy decoding and with k = 6 nothing is removed.

### 6.2 Intermediate example

A fixed k behaves very differently when the model is sure and when it is unsure. Compare the same k = 3 on a confident distribution and on a flat one.

```python
import numpy as np

confident = np.array([0.90, 0.04, 0.02, 0.01, 0.01, 0.01, 0.005, 0.005])
uncertain = np.array([0.14, 0.13, 0.13, 0.12, 0.12, 0.12, 0.12, 0.12])
k = 3

for name, p in [("confident", confident), ("uncertain", uncertain)]:
    kept = np.sort(p)[::-1][:k]
    print(f"{name}: top {k} cover {kept.sum():.2f} of the probability, weakest kept p={kept[-1]:.3f}")
```

```text
confident: top 3 cover 0.96 of the probability, weakest kept p=0.020
uncertain: top 3 cover 0.40 of the probability, weakest kept p=0.130
```

In the confident case k = 3 still lets in a token with only 2 percent probability even though one token clearly wins. In the uncertain case k = 3 throws away 60 percent of the probability even though five other tokens are almost as good as the kept ones. This is exactly the weakness that top-p sampling fixes in the next lesson.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> When OpenAI released GPT-2 in 2019 the sample texts it published were generated with top-k truncation using k = 40. The original paper that popularised top-k sampling for story generation by Fan Lewis and Dauphin at Facebook AI Research in 2018 used k = 10. Both show how a small fixed k removes nonsense tokens while keeping the text varied.

---

## 7. Code Implementation

### 7.1 Complete implementation

First here is top-k written from scratch on logits with PyTorch and checked against the TopKLogitsWarper class that Transformers uses inside generate.

```python
import torch
from transformers.generation import TopKLogitsWarper

def top_k_logits(logits, k):
    kth_best = torch.topk(logits, k).values[..., -1, None]
    return logits.masked_fill(logits < kth_best, float("-inf"))

torch.manual_seed(0)
logits = torch.randn(1, 10)

mine = top_k_logits(logits, 3)
library = TopKLogitsWarper(top_k=3)(None, logits)

print("kept positions:", torch.isfinite(mine).nonzero()[:, 1].tolist())
print("same as Transformers:", torch.equal(mine, library))

probs = torch.softmax(mine, dim=-1)
print("probabilities:", [round(p, 3) for p in probs[0].tolist()])
next_token = torch.multinomial(probs, num_samples=1)
print("sampled token id:", next_token.item())
```

```text
kept positions: [0, 3, 7]
same as Transformers: True
probabilities: [0.534, 0.0, 0.0, 0.202, 0.0, 0.0, 0.0, 0.264, 0.0, 0.0]
sampled token id: 7
```

Now the same filter through model.generate with GPT-2 at two values of k. top_p=1.0 switches top-p off so only top-k affects the result.

```python
import torch
from transformers import AutoModelForCausalLM, AutoTokenizer

tokenizer = AutoTokenizer.from_pretrained("gpt2")
model = AutoModelForCausalLM.from_pretrained("gpt2")

inputs = tokenizer("The scientist discovered", return_tensors="pt")

for k in [5, 50]:
    torch.manual_seed(7)
    output_ids = model.generate(
        **inputs,
        max_new_tokens=20,
        do_sample=True,
        top_k=k,
        top_p=1.0,
        temperature=1.0,
        pad_token_id=tokenizer.eos_token_id,
    )
    print(f"top_k={k}:", tokenizer.decode(output_ids[0], skip_special_tokens=True))
```

One run printed the following. Sampled text will differ across library versions and hardware.

```text
top_k=5: The scientist discovered that when a molecule is made from two different atoms, it will react with them and produce two different
top_k=50: The scientist discovered that when some water is mixed with some fat, it dissolves into something that comes with the water
```

### 7.2 Code explanation

- torch.topk finds the k largest logits and the k-th one becomes the cut off. Every logit below it is set to minus infinity so softmax gives it zero probability.
- torch.equal confirms the hand written filter matches the TopKLogitsWarper used by generate.
- torch.multinomial draws one token id according to the renormalised probabilities.
- In generate top_k=k only has an effect with do_sample=True. Passing **inputs sends the attention mask and pad_token_id avoids a warning because GPT-2 has no pad token.
- If you leave top_k unset Transformers still applies k = 50 so set top_k=0 when you want to switch it off.

### 7.3 Best coding practices

- Start with k between 20 and 50 for general text and lower it towards 5 or 10 for more focused output.
- Fix a seed while comparing values of k so that differences come from k and not from luck.
- Write down every generation parameter including the library defaults you rely on such as top_k=50 in Transformers.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers exposes top_k in generate and in GenerationConfig with a default of 50.
- vLLM takes top_k in SamplingParams where a value of 0 or -1 means no top-k filter.
- llama.cpp and Ollama expose top_k for local models.
- The Gemini and Anthropic APIs accept top_k. The OpenAI API does not.

### 8.2 Frameworks

Serving engines such as vLLM Text Generation Inference and llama.cpp implement top-k on the GPU or CPU as a cheap mask over the logits. Application frameworks such as LangChain pass top_k through only when the underlying provider supports it.

### 8.3 Tools

Printing the top 10 tokens and their probabilities at a few positions of a generation is the most useful tool here. It shows directly how many tokens a given k keeps and how much probability it throws away.

### 8.4 When to use each

Use a small k such as 5 to 10 when you want safe and focused output from a small model. Use a larger k such as 40 to 100 for more variety. When the model's confidence changes a lot from one position to the next prefer top-p from the next lesson or combine both.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Reduces the chance of selecting a very unlikely low-quality token.
- Simple to understand and configure with a single parameter.

### 9.2 Drawbacks

- A fixed k ignores how confident the model is so it keeps weak tokens when the model is sure and cuts good ones when it is unsure.
- The best k depends on the model and task and has to be tested.
- Some APIs such as OpenAI's do not offer top_k at all.

### 9.3 Trade-offs

A smaller k produces more reliable but less varied text while a larger k allows more variety but risks including weaker candidate tokens.

### 9.4 Common mistakes

- Setting k too small for a creative task which makes the output repetitive.
- Setting k so large that it removes almost nothing.
- Forgetting that Transformers applies top_k=50 by default and then wondering why results differ from another engine.
- Setting top_k without do_sample=True in Transformers so that it has no effect.

---

## 10. Best Practices

### 10.1 Industry standards

Common open source defaults are k = 50 in Transformers and k = 40 in llama.cpp and Ollama and they are usually paired with a temperature below 1 or with top-p.

### 10.2 Optimization techniques

Test several k values on representative prompts to find a good balance between reliability and variety.

### 10.3 Performance recommendations

Top-k costs almost nothing next to the forward pass of the model. If output quality varies a lot between confident and uncertain positions move to top-p from the next lesson rather than searching for a perfect k.

---

## 11. Real Company Usage

### 11.1 Google

The Gemini API accepts topK inside generationConfig alongside temperature and topP for models that support it.

### 11.2 OpenAI

OpenAI's GPT-2 release in 2019 published samples generated with top-k truncation at k = 40. The current OpenAI API does not expose top_k and offers top_p instead.

### 11.3 Meta

Researchers at Facebook AI Research introduced top-k sampling for open ended text in the 2018 paper Hierarchical Neural Story Generation by Fan Lewis and Dauphin which used k = 10.

### 11.4 Anthropic

Anthropic's Messages API has a top_k parameter and its documentation describes it as an advanced option meant to remove long tail low probability responses.

### 11.5 Amazon

On Amazon Bedrock top_k is model specific. The Converse API's common inference configuration covers temperature and topP and model specific fields such as top_k are passed separately for the models that support them.

### 11.6 Microsoft

Azure OpenAI follows the OpenAI API so it offers top_p but not top_k.

### 11.7 Production architecture

A typical self hosted system sets top_k together with temperature and top_p in one generation config per feature and logs that config with every request.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a tool that generates text with several different k values and compares output quality and variety.

### 12.2 Step-by-step implementation

1. Choose a fixed prompt to test across different k values.
2. Generate text using a small moderate and large k value.
3. Compare coherence and variety across the three outputs.
4. Determine which k value best fits a specific target use case.

### 12.3 Production-ready approach

A production-ready approach tunes k specifically for the target application testing it alongside temperature for the best overall balance.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is moving a prompt from Transformers to another engine and getting noticeably different text. Transformers silently applies top_k=50 while vLLM applies no top-k filter unless you set one. Always set top_k explicitly in both places.

### 13.2 Debugging techniques

If output repeats itself log the top tokens at a few positions and check how many survive the filter. If only one or two survive most of the time k is too small or temperature is too low.

### 13.3 Monitoring

Monitor output diversity and quality in production adjusting k if user feedback suggests output feels too narrow or too erratic.

### 13.4 Logging

Log the k value used for each generation request aiding future debugging and tuning.

### 13.5 Security

Even with top-k filtering validate generated content in sensitive applications since some unpredictability still remains.

### 13.6 Cost optimization

Top-k filtering adds minimal extra compute cost making it a cheap and effective way to improve generation reliability.

---

## 14. Summary

### 14.1 Key takeaways

- Top-k sampling restricts token selection to only the k highest scoring tokens.
- It reduces the chance of selecting a very unlikely low-quality token.
- Choosing the right k value depends on the specific application's needs.

### 14.2 Important points to remember

- k = 1 is greedy decoding and k equal to the vocabulary size is plain sampling.
- A fixed k does not adapt to how confident or uncertain the model is at each step.
- Transformers uses top_k=50 by default when do_sample=True.
- The next lesson covers top-p sampling which keeps a flexible set based on total probability.

### 14.3 Quick revision

Top-k sampling restricts token selection to only the k highest scoring candidates before sampling reducing the chance of picking a very unlikely token. The next lesson covers top-p sampling a more flexible alternative that adapts its candidate pool based on total probability rather than a fixed count.

