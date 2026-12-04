# Next-Token Prediction

*AI Engineer › Deep Learning Fundamentals › Large Language Models (LLMs)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/next-token-prediction

The previous lesson covered vocabulary the fixed set of tokens a model knows. This lesson covers next token prediction. At every generation step the model gives a probability to each token in that set and one token is then chosen.

![Tokens so far used by the model to predict the most likely next token repeated to generate text](../images/next-token-prediction/1785844119656-438034378.png)

*This is exactly what next token prediction does: it repeatedly predicts one more token at a time to build up generated text.*

---

## 1. Introduction

### 1.1 What is it?

Next token prediction is the core task a language model performs. Given all the tokens so far the model outputs a probability for every token in its vocabulary saying how likely each one is to come next. A separate decoding step then picks one token from that distribution. Picking the most likely token is only one option.

### 1.2 Why does it exist?

Next-token prediction exists because it gives a language model a simple well-defined training and generation task learnable directly from huge amounts of raw text.

### 1.3 Why should you learn it?

Next-token prediction is the fundamental mechanism behind every large language model and understanding it makes the rest of this module far easier to follow.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Reading the beginning of a familiar phrase a person can often guess the next word before it is spoken. A language model performs this exact same guessing game at every single step of generating text.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants a model that can write coherent text automatically without needing hand-crafted rules for every situation. Next-token prediction solves this by learning from data alone what word is likely to come next in any context.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a task like next-token prediction there would be no simple scalable way to train a model to generate fluent coherent text from massive amounts of raw text data.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Next token prediction | Estimating the probability of every possible next token given the preceding tokens |
| Logits | The raw scores the model outputs. There is one per vocabulary token and they can be any real number |
| Softmax | The function that turns logits into probabilities that are all positive and add up to 1 |
| Probability distribution | The full set of probabilities over the vocabulary for the next position |
| Cross entropy loss | The training loss. It is minus the log of the probability the model gave to the true next token |
| Perplexity | e raised to the average cross entropy. Lower means the model is less surprised by the text |
| Autoregressive generation | Repeating next token prediction and feeding each new token back in as covered in the Generative Models module |

### 3.2 Fundamental principles

Given text so far like The cat sat on the the model scores every token in the vocabulary. In the diagram the highest scoring token is mat. A real model may prefer something else: GPT-2 actually ranks floor first as the code in section 7 shows. Both are reasonable continuations and that is the point. The model learns a spread of plausible next tokens not one fixed answer.

![The text so far being scored across every token in the vocabulary with mat as the highest scoring token](../images/next-token-prediction/1785775195228-291045490.png)

*This scoring process happens at every single step of text generation choosing the next piece of the sequence.*

### 3.3 Important components

- The preceding text providing context for the prediction.
- A probability for every token in the vocabulary covered in the previous lesson produced by the output layer and a softmax.
- A selection method that chooses which token to actually use. Greedy choice takes the top token and sampling methods such as temperature top k and top p are covered in later lessons of this module.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Take the sequence of tokens generated or provided so far.
> - Pass this sequence through the model to get one logit for every token in the vocabulary at the last position.
> - Apply softmax to turn the logits into probabilities.
> - Select a token from these probabilities either the highest one or a sampled one.
> - Add this new token to the sequence and repeat the process.

### 4.2 Internal processing

Internally the transformer turns each position into a hidden vector. The output layer multiplies the last hidden vector by a matrix with one row per vocabulary token which gives one logit per token. Softmax then turns these logits into probabilities.

### 4.3 Data flow

The sequence so far flows through the model and out come scores for every vocabulary token. The selected token flows back in as part of the sequence for the next prediction.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The model predicts the next token. It appends this token to the text so far. It predicts the next token again repeating this loop.

![The model predicting the next token appending it to the text so far and predicting the next token again](../images/next-token-prediction/1785775196551-324374292.png)

*This repeating loop is exactly the autoregressive generation process covered in an earlier module applied specifically to language modeling.*

### 5.2 Component interaction

- Next-token prediction relies directly on the vocabulary covered in the previous lesson.
- It is a specific application of the autoregressive generation covered in an earlier module.
- The context window covered in the next lesson limits how much preceding text the model can actually use for this prediction.

### 5.3 Scalability considerations

The output layer alone costs a multiplication of the hidden vector by a V by d matrix at every step. For GPT-2 that is 50,257 × 768 numbers per generated token. Long sequences add cost too because attention looks at every earlier token. KV caching reuses earlier work so each new step only processes the newest token.

### 5.4 Where it fits in production

Next-token prediction runs at every single step of text generation in every production language model deployment.

---

## 6. Examples

### 6.1 Beginner example

Manually guessing the next word in a simple familiar sentence then comparing it to what a language model predicts.

The code below shows the top five next tokens and their probabilities for an Indian example. Try guessing first.

```python
import torch
from transformers import AutoModelForCausalLM, AutoTokenizer

tokenizer = AutoTokenizer.from_pretrained("gpt2")
model = AutoModelForCausalLM.from_pretrained("gpt2")
model.eval()

input_ids = tokenizer("The capital of India is", return_tensors="pt").input_ids
with torch.no_grad():
    logits = model(input_ids).logits[0, -1]

probs = torch.softmax(logits, dim=-1)
top = torch.topk(probs, 5)
for p, i in zip(top.values, top.indices):
    print(f"{tokenizer.decode(i)!r:12} {p.item():.3f}")
print("Sum of all probabilities:", round(probs.sum().item(), 4))

```

Output:

```text
' the'       0.113
' a'         0.058
' home'      0.042
' India'     0.041
' now'       0.033
Sum of all probabilities: 1.0

```

Many readers guess New Delhi but the small GPT-2 model spreads its probability across many grammatical continuations. The model predicts likely text not facts. Larger and better trained models put much more probability on the right answer.

### 6.2 Intermediate example

Measuring how surprised a model is by a sentence using cross entropy loss and perplexity.

During training the model is scored on every position at once. Passing labels equal to the input makes Hugging Face shift them by one and compute the cross entropy of each true next token. The code compares a normal sentence with the same words shuffled.

```python
import math
import torch
from transformers import AutoModelForCausalLM, AutoTokenizer

tokenizer = AutoTokenizer.from_pretrained("gpt2")
model = AutoModelForCausalLM.from_pretrained("gpt2")
model.eval()

for text in ["The cat sat on the mat.", "Mat the on sat cat the."]:
    ids = tokenizer(text, return_tensors="pt").input_ids
    with torch.no_grad():
        loss = model(ids, labels=ids).loss
    print(f"{text:26} loss={loss.item():.2f}  perplexity={math.exp(loss.item()):.1f}")

```

Output:

```text
The cat sat on the mat.    loss=4.50  perplexity=90.2
Mat the on sat cat the.    loss=8.52  perplexity=5013.8

```

The shuffled sentence has a much higher loss because the model gave low probability to each actual next token. Pretraining is nothing more than lowering this loss across trillions of tokens.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Every response a chat assistant produces comes from repeatedly running next token prediction one token at a time until the model emits an end of turn token or hits a length limit. Instruction tuning and RLHF change which tokens get high probability but the generation mechanism stays the same.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example running one step of next token prediction with GPT-2 and picking the highest scoring token.

```python
import torch
from transformers import AutoModelForCausalLM, AutoTokenizer

tokenizer = AutoTokenizer.from_pretrained("gpt2")
model = AutoModelForCausalLM.from_pretrained("gpt2")
model.eval()

input_ids = tokenizer("The cat sat on the", return_tensors="pt").input_ids
with torch.no_grad():
    logits = model(input_ids).logits

print("Logits shape:", tuple(logits.shape))
next_token_id = torch.argmax(logits[0, -1]).item()
print("Predicted next token:", repr(tokenizer.decode(next_token_id)))

```

Output:

```text
Logits shape: (1, 5, 50257)
Predicted next token: ' floor'

```

### 7.2 Code explanation

- logits has shape batch × sequence length × vocabulary size. Here that is 1 × 5 × 50,257 so there is a score for every token at each of the 5 positions.
- logits[0, -1] takes the scores at the last position which are the predictions for the next token.
- argmax picks the single highest scoring token which is greedy decoding. No softmax is needed for argmax because softmax does not change the order.
- Scores at earlier positions are predictions for tokens that are already in the input. They are what training uses.

### 7.3 Best coding practices

- Always look at the scores for the very last position in the sequence when predicting the next token.
- Consider sampling methods covered in later lessons of this module instead of always picking the highest scoring token.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers providing built-in next-token prediction through model outputs and the generate function.
- PyTorch and TensorFlow supporting custom next-token prediction implementations.

### 8.2 Frameworks

Every causal language model framework is built around next-token prediction as its core underlying mechanism.

### 8.3 Tools

Tools such as the Hugging Face generate method with output_scores=True and return_dict_in_generate=True return the scores at every step so you can inspect which alternatives the model considered.

### 8.4 When to use each

Use the highest scoring token when you need repeatable output such as extraction or classification. Use sampling covered in later lessons when more varied creative output is desired.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Provides a simple well-defined task that scales to massive amounts of training data.
- Naturally supports generating fluent coherent text one step at a time.

### 9.2 Drawbacks

- Always choosing the highest scoring token can lead to repetitive or overly predictable text.
- Errors in early predictions can compound across a long generated sequence.

### 9.3 Trade-offs

Always picking the highest scoring token produces consistent output but can feel repetitive while sampling introduces variety at the cost of some predictability.

### 9.4 Common mistakes

- Always using the highest scoring token when the task actually benefits from more varied output.
- Ignoring the context window limit covered in the next lesson when working with long text sequences.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice uses next-token prediction as the fundamental generation mechanism layering sampling strategies on top for more natural output.

### 10.2 Optimization techniques

Use a KV cache so earlier tokens are not recomputed at every step. The generate method in Hugging Face Transformers does this by default.

### 10.3 Performance recommendations

Monitor generation quality across many predicted tokens not just the accuracy of a single next-token prediction.

---

## 11. Real Company Usage

### 11.1 Google

Google's Gemini models and its open Gemma models are pretrained with a next token prediction objective on large text corpora.

### 11.2 OpenAI

OpenAI's GPT papers from GPT-1 to GPT-3 describe pretraining with a plain language modelling objective which is next token prediction.

### 11.3 Meta

Meta's Llama papers describe the same objective and the released Llama weights let anyone inspect the next token probabilities directly with code like the examples in this lesson.

### 11.4 Anthropic

Anthropic's Claude models are pretrained to predict the next token and then fine tuned to follow instructions. Their API returns a stop reason such as end_turn or max_tokens which tells you why the token loop stopped.

### 11.5 Amazon

Amazon's Nova models on Bedrock generate output token by token and Bedrock reports input and output token counts for every call.

### 11.6 Microsoft

Microsoft's Phi small language models are trained with next token prediction and are often used to show that carefully chosen training data matters as much as model size.

### 11.7 Production architecture

Every production text generation system runs next-token prediction repeatedly one step at a time to build a complete response.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a simple tool that shows the top candidate next tokens and their scores for a given piece of text.

### 12.2 Step-by-step implementation

1. Load a pretrained language model and tokenizer.
2. Accept a piece of starting text as input.
3. Compute scores for every token in the vocabulary as the next token.
4. Display the top several candidate tokens along with their scores.

### 12.3 Production-ready approach

A production-ready approach combines next-token prediction with an appropriate sampling strategy covered in later lessons to balance coherence and variety.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is always selecting the highest scoring token which often produces repetitive or robotic sounding text over long outputs. Another is reading logits from the wrong position: the next token prediction is at index -1 not 0.

### 13.2 Debugging techniques

If generated text seems repetitive inspect whether a sampling strategy is being applied or if the highest scoring token is always chosen.

### 13.3 Monitoring

Monitor generation quality and diversity in production since next-token prediction choices directly shape user-facing output.

### 13.4 Logging

Log the selection strategy used for each generation request helping diagnose quality issues later.

### 13.5 Security

Set firm generation limits to prevent excessively long outputs from repeated next-token prediction steps.

### 13.6 Cost optimization

Caching previous computations during generation reduces the compute cost of each additional next-token prediction step.

---

## 14. Summary

### 14.1 Key takeaways

- Next-token prediction scores every token in the vocabulary and selects the next one.
- Repeating this process one token at a time produces generated text.
- It is the fundamental mechanism behind every modern language model.

### 14.2 Important points to remember

- Always choosing the highest scoring token can lead to repetitive text.
- This process depends directly on the vocabulary covered in the previous lesson.
- The next lesson covers context window how much previous text the model can actually use.

### 14.3 Quick revision

Next-token prediction scores every possible token in the vocabulary and selects the next one repeating this process to generate text one step at a time. The next lesson covers context window exploring the limit on how much previous text a model can actually use when making this prediction.

