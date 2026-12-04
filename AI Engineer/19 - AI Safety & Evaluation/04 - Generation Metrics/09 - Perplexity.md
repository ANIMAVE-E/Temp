# Perplexity

*AI Engineer › AI Safety & Evaluation › Generation Metrics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/perplexity

The earlier lessons in this module built up entropy cross-entropy KL divergence and information gain. Perplexity closes the module by turning cross-entropy into the single most common number for judging how well a language model predicts text. A language model here simply means a model that reads text as a sequence of tokens (words or pieces of words) and gives a probability to every possible next token.

![A model's predicted probabilities measuring how surprised the model is with lower perplexity meaning better predictions](../images/perplexity/1785870018735-530328843.png)

*This is exactly what perplexity measures: how surprised a model is by real text with lower perplexity meaning the model predicts that text more confidently and correctly.*

---

## 1. Introduction

### 1.1 What is it?

Perplexity is the exponential of the average negative log probability a model gives to each actual token in a piece of text. In symbols `perplexity = exp(average of -log q(token))` which is exactly `exp(cross-entropy)`. Lower values mean the model finds the text less surprising and more predictable.

### 1.2 Why does it exist?

Raw cross-entropy values such as 2.3 nats per token are hard to picture. Perplexity turns that same number into an effective number of choices. A perplexity of 10 means the model is on average as unsure as if it were picking uniformly among 10 equally likely next tokens.

### 1.3 Why should you learn it?

Perplexity is reported in language model papers training dashboards and quantization reports. Knowing exactly how it is computed lets you tell when two perplexity numbers can be compared and when they cannot.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a fair six sided die. Before every roll you have six equally likely outcomes so your perplexity about the next roll is exactly 6. If someone gives you a loaded die and you know it lands on six half the time you are less surprised on average and your perplexity drops below 6. A language model works the same way with tokens instead of die faces.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team in Bengaluru fine-tunes two open models on Hindi and English customer support chats. Before spending money on human review they compute perplexity on 2,000 held-out chats. Model A scores 8.1 and model B scores 12.4 with the same tokenizer so model A predicts this kind of text better and goes forward for task level testing.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The cross-entropy lesson earlier in this module showed that cross-entropy is the loss a language model is trained to minimize. Perplexity is just that loss put through the exponential so it becomes the standard metric for evaluation and comparison.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Token | One unit of text the model predicts such as a word or a piece of a word |
| Negative log likelihood | Minus the log of the probability the model gave to the token that actually came next |
| Perplexity | The exponential of the average negative log likelihood per token |
| Branching factor | The intuition behind perplexity: the number of equally likely choices that would give the same uncertainty |
| Held-out text | Text the model was not trained on used to fairly evaluate its predictions |
| Exponentiation | Raising e (or 2) to a power which is the step that converts average loss into perplexity |

### 3.2 Fundamental principles

Perplexity uses the same base as the loss. With natural log loss in nats perplexity is `e^loss` and with log base 2 loss in bits it is `2^loss`. Both give the same perplexity. The smallest possible value is 1 for a model that gives probability 1 to every correct token. A model that spreads probability uniformly over a vocabulary of V tokens has perplexity exactly V.

![Cross-entropy loss as the raw training signal value compared with perplexity transforming that loss into a more intuitive interpretable number](../images/perplexity/1785870021073-904853371.png)

*This comparison is exactly why perplexity not raw loss is the number most commonly reported when describing language model quality.*

### 3.3 Important components

- Cross-entropy loss from the cross-entropy lesson in this module as the value perplexity is derived from.
- Held-out text as the data used to fairly measure perplexity.
- Exponentiation as the operation that converts average loss into the final perplexity score.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Run the model on held-out test text and read the probability it gave to each actual next token.
> - Take minus the log of each of those probabilities.
> - Average those values over all predicted tokens to get the cross-entropy.
> - Exponentiate that average to get the perplexity.

### 4.2 Internal processing

For a causal language model the prediction at position t is scored against the token at position t+1 so the labels are the input tokens shifted by one. Padding tokens are left out of the average. Libraries such as Hugging Face Transformers do this shift for you when you pass `labels` to the model and return the mean loss over the predicted tokens.

![A model predicting probabilities for test text computing average cross-entropy loss exponentiating it to get the perplexity score](../images/perplexity/1785870022968-587948676.png)

*This flow is exactly the mathematical process turning a model's predictions on real text into a single reported perplexity number.*

### 4.3 Data flow

A low perplexity means the model gives high probability to the tokens that actually appear. A high perplexity means the model is often surprised. For example average token probabilities of 0.7 0.8 and 0.8 give a perplexity of about 1.31 while a model that gave each token only 0.1 would score 10.

![Low perplexity meaning the model confidently predicts correctly and high perplexity meaning the model is often surprised](../images/perplexity/1785870025476-811124056.png)

*This is exactly how to read a reported perplexity number when comparing models or tracking training progress.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A trained language model gets evaluated on held-out test text with a perplexity score computed from its predictions used to compare models or track training progress.

![A trained language model evaluated on held-out test text perplexity score computed used to compare models or track training progress](../images/perplexity/1785870027873-338695414.png)

*This end-to-end view is exactly how perplexity fits into a typical model evaluation workflow.*

### 5.2 Component interaction

- Entropy from the first lesson of this module is the lowest cross-entropy any model can reach on the text so 2 to the entropy in bits is the lowest reachable perplexity.
- Cross-entropy from the second lesson is the value perplexity is computed from.
- The next lesson Objective Function starts the Optimization module which explains how training pushes this loss and therefore the perplexity down.

### 5.3 Scalability considerations

Perplexity needs only one forward pass over the text and no generation so it is cheap even for large models. Text longer than the model context window is split into chunks. A sliding window with an overlap gives every token more context and a slightly lower and more honest perplexity than cutting the text into disjoint blocks.

### 5.4 Where it fits in production

Production teams commonly track perplexity on validation data throughout training and fine-tuning to monitor progress.

---

## 6. Examples

### 6.1 Beginner example

Check the two edge cases by hand. A model that is perfectly sure and correct scores 1 and a model that spreads probability evenly over 50 tokens scores exactly 50.

```python
import math

def perplexity(correct_token_probs):
    avg_nll = -sum(math.log(p) for p in correct_token_probs) / len(correct_token_probs)
    return math.exp(avg_nll)

print(perplexity([1.0, 1.0, 1.0]))               # 1.0, perfectly sure and correct
print(round(perplexity([1 / 50] * 10), 6))       # 50.0, uniform over 50 tokens
print(round(2 ** (-math.log2(0.25)), 6))         # 4.0, base 2 gives the same answer

```

### 6.2 Intermediate example

Compare two models on the same four tokens of held-out text using the probability each gave to the correct token. Model A scores about 2.4 and model B about 5.1 so model A predicts this text better. Both share one tokenizer here which is what makes the comparison fair.

```python
import math

def perplexity(correct_token_probs):
    avg_nll = -sum(math.log(p) for p in correct_token_probs) / len(correct_token_probs)
    return math.exp(avg_nll)

model_a = [0.5, 0.25, 0.6, 0.4]
model_b = [0.2, 0.1, 0.3, 0.25]
print(round(perplexity(model_a), 3))   # 2.403
print(round(perplexity(model_b), 3))   # 5.081

```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team tracks validation perplexity during a fine-tuning run. Training perplexity keeps falling but validation perplexity starts rising after the second epoch. That gap is an early warning of overfitting so they keep the checkpoint from the end of epoch two.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a simplified illustration of computing perplexity from a sequence of predicted probabilities.

```python
import math

# A simplified illustration of computing perplexity

def cross_entropy_loss(predicted_probabilities, true_token_index):
    true_probability = predicted_probabilities[true_token_index]
    return -math.log(true_probability)

def compute_perplexity(predictions_per_position, true_tokens):
    total_loss = 0
    for predicted_probs, true_token in zip(predictions_per_position, true_tokens):
        total_loss += cross_entropy_loss(predicted_probs, true_token)
    average_loss = total_loss / len(true_tokens)
    return math.exp(average_loss)

if __name__ == "__main__":
    predictions_per_position = [
        [0.7, 0.2, 0.1],
        [0.1, 0.8, 0.1],
        [0.05, 0.15, 0.8],
    ]
    true_tokens = [0, 1, 2]
    perplexity = compute_perplexity(predictions_per_position, true_tokens)
    print(f"Perplexity: {perplexity:.4f}")   # Perplexity: 1.3069
```

### 7.2 Code explanation

- cross_entropy_loss computes the negative log probability for a single next-token prediction.
- compute_perplexity averages that loss across the sequence then exponentiates the result.
- The correct tokens received 0.7 0.8 and 0.8 so the average loss is about 0.268 nats and the perplexity is about 1.31 meaning the model is nearly as sure as picking from 1.3 options.

The same calculation with a real Transformers model takes one line once you have the loss. This tiny model is randomly initialized so its perplexity lands close to the vocabulary size of 1000 exactly as the uniform guessing rule predicts. With a trained model and real text the same code gives a much lower number.

```python
import math
import torch
from transformers import GPT2Config, GPT2LMHeadModel

torch.manual_seed(0)
config = GPT2Config(vocab_size=1000, n_positions=64, n_embd=64, n_layer=2, n_head=2,
                    bos_token_id=0, eos_token_id=0)
model = GPT2LMHeadModel(config).eval()   # tiny untrained model, nothing is downloaded

input_ids = torch.randint(0, config.vocab_size, (1, 32))
with torch.no_grad():
    out = model(input_ids, labels=input_ids)   # labels are shifted by one inside the model

print(round(out.loss.item(), 2))         # 6.92, close to log(1000)
print(round(math.exp(out.loss.item())))  # 1011, an untrained model is close to guessing among 1000 tokens

```

### 7.3 Best coding practices

- Average the per-token losses first and exponentiate once at the end. Averaging per-batch perplexities gives a different and wrong number.
- Exclude padding tokens from the average.
- Always compute perplexity on held-out data never on data the model was trained on.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers returns the mean token loss when you pass labels to a causal language model so perplexity is one exp call away.
- Hugging Face Evaluate has a ready perplexity metric.
- EleutherAI lm-evaluation-harness reports word and byte level perplexity on datasets such as WikiText.
- PyTorch provides the cross-entropy loss that all of these are built on.

### 8.2 Frameworks

Training frameworks built on PyTorch log the training and validation loss and many also show it as perplexity. If yours does not just apply `exp` to the mean validation loss.

### 8.3 Tools

Experiment trackers such as TensorBoard or Weights and Biases plot loss and perplexity curves over time which makes it easy to see when validation perplexity stops improving.

### 8.4 When to use each

Use perplexity to compare checkpoints of one model or models that share a tokenizer on the same held-out text. Use task metrics and human or model graded evaluation when you need to know whether outputs are actually useful.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Perplexity is simple to compute and needs only one forward pass.
- It directly reflects how well a model predicts real text of the kind you care about.
- It gives a smooth signal for tracking training and fine-tuning.

### 9.2 Drawbacks

- Perplexity does not directly measure real-world task usefulness factual accuracy or safety.
- Comparing perplexity across models with different tokenizers or vocabularies can be misleading because the number is per token.
- It needs the probability of every token so it cannot be computed for an API that does not return log probabilities.

### 9.3 Trade-offs

Perplexity trades direct task relevance for a cheap broadly applicable measure of raw predictive quality. When tokenizers differ normalize to bits per byte or bits per character so models are scored on the same unit of text.

### 9.4 Common mistakes

- Comparing perplexity scores across models with different tokenizers as if they were on the same scale.
- Assuming lower perplexity always means better real-world task performance without checking other metrics too.
- Forgetting that a model trained on data that overlaps the test set will report an unrealistically low perplexity.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice reports perplexity alongside task benchmarks and human or model graded evaluation rather than relying on it alone.

### 10.2 Optimization techniques

Track perplexity on both training and validation data. A widening gap between the two is the clearest early sign of overfitting during fine-tuning.

### 10.3 Performance recommendations

Only compare perplexity scores between models using the same tokenizer and the same evaluation text or convert to bits per byte when the tokenizers differ.

---

## 11. Real Company Usage

### 11.1 Google research

The Transformer-XL paper from Carnegie Mellon University and Google Brain (2019) reported its gains as lower perplexity on WikiText-103 and other language modelling benchmarks.

### 11.2 OpenAI

The GPT-2 paper (2019) reported zero-shot perplexity on datasets such as WikiText-2 WikiText-103 and Penn Treebank to show how well one model predicted text it was never trained on.

### 11.3 Meta

Facebook AI Research reported WikiText-103 perplexity in papers such as Adaptive Input Representations for Neural Language Modeling (2019).

### 11.4 Hugging Face

The Hugging Face Transformers documentation has a guide on the perplexity of fixed-length models that computes GPT-2 perplexity with a sliding window which is a good reference implementation.

### 11.5 EleutherAI

EleutherAI lm-evaluation-harness is an open source evaluation tool used by many open model teams and it includes perplexity tasks such as WikiText.

### 11.6 Quantization research

Quantization methods such as GPTQ and AWQ report WikiText-2 perplexity before and after compressing a model. A small rise in perplexity shows the compressed model still predicts text almost as well.

### 11.7 Production architecture

A typical training pipeline evaluates validation loss every few hundred steps logs it as perplexity and keeps the checkpoint with the lowest validation perplexity.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool computing perplexity for several simulated prediction sequences of varying quality.

### 12.2 Step-by-step implementation

1. Implement the negative log likelihood and perplexity functions.
2. Test with a sequence of confident correct predictions and a sequence of uncertain ones.
3. Check that a uniform model over V tokens gives perplexity V.
4. Compare the scores and decide which simulated model you would pick.

### 12.3 Production-ready approach

A production-ready approach uses a framework loss on held-out data averages over real tokens only and compares scores only across models sharing a tokenizer or in bits per byte.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are computing perplexity on training data averaging perplexities per batch instead of averaging the losses and including padding tokens in the average.

### 13.2 Debugging techniques

When perplexity seems unexpectedly low or high check the label shift the padding mask the tokenizer and that the text was genuinely held out. A perplexity close to the vocabulary size means the model is effectively guessing at random.

### 13.3 Monitoring

Track validation perplexity over time and watch for sudden increases that could signal overfitting a learning rate problem or a bad data batch.

### 13.4 Logging

Log the exact dataset tokenizer context length and stride used to compute perplexity for every evaluation run so later numbers can be compared fairly.

### 13.5 Security

Keep held-out evaluation text strictly separate from training data. Leaked test text makes perplexity look better than the model really is.

### 13.6 Cost optimization

Perplexity reuses a single forward pass so evaluating a few thousand held-out samples regularly costs very little compared with training.

---

## 14. Summary

### 14.1 Key takeaways

- Perplexity is the exponential of the average per-token cross-entropy.
- Lower perplexity means better predictions and a uniform model over V tokens scores V.
- Compare it only across models sharing the same tokenizer and evaluation text.

### 14.2 Important points to remember

- Always compute perplexity on held-out data.
- Average the losses first and exponentiate once.
- The next lesson Objective Function starts the Optimization module.

### 14.3 Quick revision

Perplexity equals exp of the average negative log probability of the correct tokens. Lower values indicate better more confident predictions. The next lesson Objective Function begins the Optimization module.

