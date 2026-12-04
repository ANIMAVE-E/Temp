# Uncertainty Estimation

*AI Engineer › AI Safety & Evaluation › Hallucination & Reliability* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/uncertainty-estimation

The previous lesson on Calibration checked whether a model's stated confidence matches how often it is actually right. This lesson goes one level deeper. Uncertainty Estimation asks how much the model does not know about this particular input and why. A calibrated score tells you how much to trust an answer on average. An uncertainty estimate tells you whether this specific answer sits on solid ground or at the edge of what the model has learned.

![A model facing a question at the very edge of what it genuinely knows uncertainty estimation quantifying exactly how much it genuinely does not know a precise measure of genuine ignorance not just a rough confidence number](../images/uncertainty-estimation/1785973201886-12251111.png)

*This is exactly what uncertainty estimation provides: a precise technical measure of genuine ignorance deeper than a rough confidence number.*

---

## 1. Introduction

### 1.1 What is it?

Uncertainty Estimation is the set of techniques that put a number on how unsure a model is about one specific input. For a classifier that number can come from the spread of its predicted probabilities. For a large language model it usually comes from token log probabilities or from how much several sampled answers disagree with each other. The output is a signal such as entropy in bits that a system can compare against a threshold before it answers.

### 1.2 Why does it exist?

A single confidence score hides two very different situations. In the first the question is genuinely ambiguous and any model would be unsure. In the second the question is outside what the model has seen and it should not answer at all. Calibration from the previous lesson cannot tell these apart because it only checks averages over many questions. Uncertainty estimation exists to measure doubt per input and where possible to separate doubt that comes from noisy data from doubt that comes from missing knowledge.

### 1.3 Why should you learn it?

LLMs sound equally fluent when they are right and when they are making things up. In a banking chatbot or a medical information app that fluency is dangerous. If you can measure uncertainty you can decide when to answer and when to hedge or search or hand over to a human. That decision is the subject of the next lesson on Fallback Strategies and it is only as good as the uncertainty signal you feed it.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Ask an experienced doctor in a district hospital about a common viral fever and she answers at once. Ask about a rare tropical disease she has read about only once and she says she needs to check with a specialist. She is not just less confident. She knows exactly which kind of not knowing it is. Uncertainty estimation tries to give a model the same self-awareness.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An insurance claims assistant in Pune answered policy questions with a single confidence score taken from the model's own self-rating. The score was 0.9 almost every time including for questions about a policy the company launched after the model's training cutoff. The team replaced self-rating with sampling five answers and measuring their disagreement. Questions about the new policy produced five different answers and were routed to a human agent instead of being answered wrongly.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Confidence Scoring and Calibration covered in the last two lessons tell you how trustworthy scores are in aggregate. Production systems need a per-request signal that rises when the model is outside its knowledge. Uncertainty estimation provides that signal and the next lesson turns it into an action.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Uncertainty estimation | Measuring how unsure a model is about one specific input |
| Aleatoric uncertainty | Uncertainty from noise or ambiguity in the data itself. More data does not remove it |
| Epistemic uncertainty | Uncertainty from missing knowledge. It shrinks when the model sees more relevant data |
| Entropy | A measure of spread in a probability distribution in bits. 0 means certain and log2(k) is the maximum for k options |
| Token log probability | The log of the probability an LLM assigned to each generated token. Many APIs can return it |
| Semantic entropy | Entropy over clusters of sampled answers that mean the same thing rather than over exact strings |
| Ensemble disagreement | How much several models or several sampled runs disagree on the same input |

### 3.2 Fundamental principles

Two ideas carry this lesson. First uncertainty must be measured per input not only on average. Second total uncertainty splits into an aleatoric part and an epistemic part. If five models trained on different data all say 50 percent the question is ambiguous and that is aleatoric. If they confidently disagree with each other the input is outside their shared knowledge and that is epistemic. Fallback decisions care most about the epistemic part because that is where a model is likely to hallucinate.

![Calibration covered in the previous lesson validating that confidence matches real accuracy compared with Uncertainty Estimation directly quantifying how much the model genuinely does not know](../images/uncertainty-estimation/1785973203930-450100430.png)

*This comparison shows exactly how uncertainty estimation goes a step deeper than calibration checking alone.*

### 3.3 Important components

- A source of variation such as several sampled answers or an ensemble of models or dropout kept on at inference time.
- A way to group equivalent outputs so that 100 and one hundred degrees count as the same answer.
- A score such as entropy or agreement rate or mean token probability.
- Thresholds tuned on a labelled validation set that map the score to answer or hedge or fallback.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The question arrives and the system generates several answers with temperature above zero or reads the token log probabilities of one answer.
> - Equivalent answers are normalised and grouped into meaning clusters.
> - A score is computed. Common choices are entropy over clusters and the share of samples in the largest cluster and the mean token probability.
> - The score is compared with a threshold chosen on validation data. Low uncertainty goes straight to the user. High uncertainty is passed to the fallback layer.

### 4.2 Internal processing

Internally every method needs some variation to measure. Sampling methods use the randomness of decoding. Log probability methods use the model's own distribution over the next token. Ensemble and MC dropout methods use several slightly different models. Sampling works with any closed API but multiplies cost by the number of samples. Log probabilities are free with one call but only see the surface form of tokens. A model can be confident about the word Delhi and still be wrong about the fact around it.

![A question reaches an area at the edge of the model's real knowledge the model's internal uncertainty getting measured using specialized techniques checking if the measured uncertainty is high enough to warrant real caution the model genuinely knowing this confidence being warranted if low uncertainty the model genuinely not knowing signaling that clearly mattering if high uncertainty](../images/uncertainty-estimation/1785973205522-880244800.png)

*This flow is exactly the practical process behind precisely measuring genuine knowledge gaps.*

### 4.3 Data flow

Data flows from the request into the uncertainty step and then into routing. The question and optional retrieved context go to the model. The model returns N samples or one answer with log probabilities. A scoring function reduces these to one or two numbers. The router reads those numbers and passes the answer through or hands it to Fallback Strategies covered next. The scores and the final route are logged so that thresholds can be re-tuned later.

![Why uncertainty estimation matters beyond simple confidence numbers including distinguishing genuine knowledge gaps from ordinary well-calibrated uncertainty giving a deeper more technical signal than a single confidence score alone and feeding directly into Fallback Strategies covered next for handling genuine ignorance](../images/uncertainty-estimation/1785973207202-459891189.png)

*Recognizing these benefits together is exactly why uncertainty estimation adds meaningful depth beyond confidence scoring and calibration alone.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In a production design the uncertainty estimator sits between the model call and the response. A cheap first pass reads token log probabilities from the main call. Only when that pass is borderline does a second pass sample extra answers and compute semantic entropy. The result goes to a router that either returns the answer or triggers a fallback.

![A question entering the system needing an honest uncertainty assessment specialized techniques measuring the model's genuine internal uncertainty high-uncertainty cases getting flagged as genuine knowledge gaps low-uncertainty cases proceeding with confidence warranted by real knowledge](../images/uncertainty-estimation/1785973208749-390990131.png)

*This end-to-end view is exactly how a system precisely distinguishes genuine knowledge from genuine ignorance.*

### 5.2 Component interaction

- Confidence Scoring and Calibration from the previous two lessons provide the first cheap signal and make its numbers trustworthy.
- Output Stability from Module 6 used repeated sampling to test prompts. The same idea is used here to test answers.
- Fallback Strategies in the next lesson consume the uncertainty score and decide what to do with it.

### 5.3 Scalability considerations

Sampling five answers costs five times the tokens and adds latency unless the calls run in parallel. Most teams therefore run the expensive method only on a slice of traffic such as borderline or high-risk queries. Log probability based scores scale almost for free because they come back with the normal response.

### 5.4 Where it fits in production

Uncertainty estimation usually sits right after generation and before any guardrail that edits the output. In RAG systems it is often combined with a groundedness check because a model can be certain and still ignore the retrieved context.

---

## 6. Examples

### 6.1 Beginner example

The simplest uncertainty score is the entropy of a probability distribution. A peaked distribution has low entropy and a flat one has high entropy. The code compares a question the model knows well with one where three answers look equally likely.

```python
import math


def entropy(probs):
    return -sum(p * math.log2(p) for p in probs if p > 0)


confident = {"New Delhi": 0.97, "Mumbai": 0.02, "Kolkata": 0.01}
unsure = {"2016": 0.34, "2017": 0.33, "2018": 0.33}

for name, dist in [("capital of India", confident), ("launch year of a tiny startup", unsure)]:
    top = max(dist, key=dist.get)
    print(f"{name}: top={top} p={dist[top]:.2f} entropy={entropy(dist.values()):.2f} bits")

print(f"maximum possible entropy for 3 options = {math.log2(3):.2f} bits")
```

```text
capital of India: top=New Delhi p=0.97 entropy=0.22 bits
launch year of a tiny startup: top=2016 p=0.34 entropy=1.58 bits
maximum possible entropy for 3 options = 1.58 bits
```

### 6.2 Intermediate example

An ensemble lets you split total uncertainty into its two parts. Total entropy is the entropy of the averaged prediction. Aleatoric uncertainty is the average entropy of each member. Epistemic uncertainty is the difference and it is large only when members disagree. The five members here could be five fine-tuned checkpoints or five MC dropout passes.

```python
import numpy as np


def entropy(p):
    p = np.clip(p, 1e-12, 1.0)
    return float(-(p * np.log2(p)).sum())


def decompose(member_probs):
    member_probs = np.asarray(member_probs)
    mean = member_probs.mean(axis=0)
    total = entropy(mean)
    aleatoric = float(np.mean([entropy(p) for p in member_probs]))
    epistemic = total - aleatoric
    return total, aleatoric, epistemic


cases = {
    "familiar and clear": [[0.95, 0.05], [0.93, 0.07], [0.96, 0.04], [0.94, 0.06], [0.95, 0.05]],
    "familiar but ambiguous": [[0.52, 0.48], [0.49, 0.51], [0.50, 0.50], [0.51, 0.49], [0.48, 0.52]],
    "never seen before": [[0.97, 0.03], [0.05, 0.95], [0.90, 0.10], [0.08, 0.92], [0.60, 0.40]],
}

print(f"{'case':<24}{'total':>7}{'aleatoric':>11}{'epistemic':>11}")
for name, probs in cases.items():
    total, alea, epi = decompose(probs)
    print(f"{name:<24}{total:>7.2f}{alea:>11.2f}{epi:>11.2f}")
```

```text
case                      total  aleatoric  epistemic
familiar and clear         0.30       0.30       0.00
familiar but ambiguous     1.00       1.00       0.00
never seen before          1.00       0.46       0.53
```

The ambiguous case has high total uncertainty but zero epistemic uncertainty because every member agrees it is a coin flip. The unfamiliar case has members that confidently disagree so about half of its uncertainty is epistemic. That is the case where the model should not answer on its own.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A health information assistant can sample several answers to each medicine question. When the answers agree it replies normally. When they split into different dosage figures it replies that it is not sure and asks the user to consult a doctor or pharmacist. The Nature 2024 paper on semantic entropy showed that this kind of meaning-level disagreement detects confabulated answers better than naive measures that compare exact strings.

---

## 7. Code Implementation

### 7.1 Complete implementation

The script below estimates uncertainty for two questions with two signals. Semantic entropy is computed over sampled answers after normalising them into meaning clusters. Mean token probability is computed from log probabilities. In a real system SAMPLES would come from N model calls at temperature 0.7 or so and TOKEN_LOGPROBS from the API's logprobs field. Here they are fixed so that the output is reproducible.

```python
import math
import re
from collections import Counter

SAMPLES = {
    "At what temperature does water boil at sea level in Celsius?": [
        "100", "100 degrees", "100 C", "It boils at 100.", "100", "one hundred degrees", "100", "100 degrees Celsius",
    ],
    "What was the population of Mandla town in the 1921 census?": [
        "About 9000", "12000", "7500", "I am not sure", "9000", "15000", "11000", "9000 people",
    ],
}

TOKEN_LOGPROBS = {
    "At what temperature does water boil at sea level in Celsius?": [-0.01, -0.02, -0.05],
    "What was the population of Mandla town in the 1921 census?": [-1.9, -0.7, -2.3],
}

WORDS = {"one hundred": "100"}


def normalise(answer):
    text = answer.lower()
    for word, digit in WORDS.items():
        text = text.replace(word, digit)
    numbers = re.findall(r"\d+", text)
    if numbers:
        return numbers[0]
    if "not sure" in text or "do not know" in text:
        return "<abstain>"
    return re.sub(r"[^a-z ]", "", text).strip()


def semantic_entropy(answers):
    clusters = Counter(normalise(a) for a in answers)
    n = len(answers)
    ent = -sum((c / n) * math.log2(c / n) for c in clusters.values())
    return abs(ent), clusters


def mean_token_prob(logprobs):
    return math.exp(sum(logprobs) / len(logprobs))


def route(question, max_entropy=1.0, min_token_prob=0.6):
    ent, clusters = semantic_entropy(SAMPLES[question])
    token_p = mean_token_prob(TOKEN_LOGPROBS[question])
    best, votes = clusters.most_common(1)[0]
    agreement = votes / sum(clusters.values())
    if ent <= max_entropy and token_p >= min_token_prob:
        action = f"answer: {best}"
    else:
        action = "fallback: say it is unsure and offer a source"
    return ent, agreement, token_p, len(clusters), action


for q in SAMPLES:
    ent, agreement, token_p, k, action = route(q)
    print(q)
    print(f"  clusters={k} agreement={agreement:.2f} semantic_entropy={ent:.2f} bits token_p={token_p:.2f}")
    print(f"  -> {action}")
```

```text
At what temperature does water boil at sea level in Celsius?
  clusters=1 agreement=1.00 semantic_entropy=0.00 bits token_p=0.97
  -> answer: 100
What was the population of Mandla town in the 1921 census?
  clusters=6 agreement=0.38 semantic_entropy=2.41 bits token_p=0.20
  -> fallback: say it is unsure and offer a source
```

### 7.2 Code explanation

- normalise maps answers with the same meaning to one key. Real systems use an NLI model or an embedding similarity threshold for this step.
- semantic_entropy counts cluster sizes and computes entropy in bits. One cluster gives 0 bits. Eight different answers would give 3 bits.
- mean_token_prob is the geometric mean of token probabilities which is exp of the average log probability.
- route answers only when both signals look safe. The thresholds 1.0 bit and 0.6 are examples and must be tuned on labelled data.

### 7.3 Best coding practices

- Tune thresholds on a validation set where you know which answers were wrong. Do not pick them by intuition.
- Normalise answers before counting disagreement or harmless rephrasing will look like uncertainty.
- Run samples in parallel to keep latency close to a single call.
- Log the raw samples for flagged queries so reviewers can see what the model was torn between.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Log probabilities from the OpenAI Chat Completions and Responses APIs and from most open model servers such as vLLM give token level probabilities with one call.
- Hugging Face transformers can return scores from generate and compute_transition_scores turns them into per-token log probabilities for open models.
- MAPIE is an open source library for conformal prediction on scikit-learn style models. It produces prediction sets with a target coverage.
- PyTorch makes MC dropout easy. You keep dropout layers active at inference and run the same input several times.

### 8.2 Frameworks

LM-Polygraph is an open source framework that implements many LLM uncertainty methods in one place including token entropy and sampling based methods. It is useful for comparing methods on your own data before choosing one.

### 8.3 Tools

Evaluation tools from earlier modules matter here too. You need a labelled set of right and wrong answers to measure how well an uncertainty score separates them. AUROC is the usual metric for this.

### 8.4 When to use each

Use token log probabilities when you control the model or the API exposes them and cost must stay low. Use sampling and semantic entropy when you only have text output or when the stakes justify extra calls. Use ensembles or MC dropout for classical classifiers and fine-tuned models where you can run several forward passes cheaply. Use conformal prediction when you need a formal coverage guarantee such as the true label being in the returned set 90 percent of the time.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Gives a per-input signal instead of an average score.
- Separates ambiguous questions from questions outside the model's knowledge when ensembles are used.
- Sampling based methods work with any closed model API.
- Feeds a clean numeric input to fallback and escalation logic.

### 9.2 Drawbacks

- Sampling multiplies token cost and can add latency.
- A model can be consistently wrong. Five identical wrong answers produce zero entropy.
- Token probabilities measure confidence in wording rather than in facts.
- Thresholds drift when the model or prompt changes and must be re-tuned.

### 9.3 Trade-offs

The core trade-off is cost against coverage. One call with log probabilities is cheap but misses some hallucinations. Ten samples with semantic clustering catch more but cost ten times as much. Most teams layer them so the expensive check runs only when the cheap one is unsure.

### 9.4 Common mistakes

- Asking the model to rate its own confidence in words and treating that as a measured probability.
- Counting raw string differences as disagreement without normalising meaning.
- Sampling at temperature 0 and getting the same answer every time which hides real uncertainty.
- Assuming low entropy means correct. It only means consistent.

---

## 10. Best Practices

### 10.1 Industry standards

A common pattern in production LLM systems is a cheap confidence signal on every request and a deeper sampling check on risky or borderline ones. Thresholds are tuned against labelled examples and reviewed whenever the model version changes.

### 10.2 Optimization techniques

Cache uncertainty results for repeated questions. Use a smaller model for the extra samples when you only need to detect disagreement. Stop sampling early when the first three answers already agree.

### 10.3 Performance recommendations

Keep the number of samples small. Five is often enough to separate confident from confused cases. Run samples concurrently and set a time budget so the uncertainty step never doubles user-facing latency.

---

## 11. Real Company Usage

### 11.1 OpenAI log probabilities

The OpenAI API lets you set logprobs to true and request top_logprobs for each generated token. OpenAI's own cookbook shows how to use these values as confidence scores for classification and for spotting answers the model is unsure about.

### 11.2 Semantic entropy research

Researchers at the University of Oxford published Detecting hallucinations in large language models using semantic entropy in Nature in 2024. They sample several answers and cluster them by meaning and show that high entropy over meanings flags confabulations.

### 11.3 SelfCheckGPT

SelfCheckGPT from the University of Cambridge in 2023 checks a model's output by sampling more responses and testing whether they support the original. It needs only black box access so it works with closed APIs.

### 11.4 Anthropic calibration study

Anthropic's 2022 paper Language Models Mostly Know What They Know showed that large models are fairly well calibrated on multiple choice questions and can be trained to predict whether they know the answer to a question.

### 11.5 Self-consistency from Google

Google researchers introduced self-consistency in 2022. The model samples several reasoning paths and the most common final answer wins. The share of paths that agree is widely used as a simple confidence signal.

### 11.6 Deep ensembles and MC dropout

Deep ensembles from DeepMind in 2017 and MC dropout from Gal and Ghahramani in 2016 are the standard ways to estimate epistemic uncertainty in neural networks. They are still used in vision and tabular models where several forward passes are affordable.

### 11.7 Production architecture

A typical architecture looks like this. The main model call returns the answer with log probabilities. A scoring service computes mean token probability. If the score is borderline it fires four more samples in parallel and computes semantic entropy. The router then answers or passes the case to the fallback layer. Every score is logged with the request id for offline threshold tuning.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build an uncertainty checker for a small FAQ bot about Indian railway rules. It should answer common questions directly and flag questions it is unsure about.

### 12.2 Step-by-step implementation

1. Write 30 questions. Make 20 about well known rules and 10 about obscure or made up rules.
2. For each question collect five answers from a model at temperature 0.7. A local open model or saved outputs are fine.
3. Normalise and cluster the answers and compute semantic entropy and agreement rate for each question.
4. Mark each answer right or wrong by hand and compute AUROC of the entropy score as a predictor of wrong answers.
5. Pick the threshold that catches most wrong answers while flagging as few right answers as possible.

### 12.3 Production-ready approach

A production-ready version adds a token log probability pass before sampling and caches results for repeated questions. It also logs every score so you can re-tune thresholds whenever you change the model or the prompt.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is sampling with temperature 0 or with a fixed seed. Every sample comes back identical and every question looks certain. Another is forgetting to strip punctuation and casing so that 100 and 100. look like disagreement.

### 13.2 Debugging techniques

Pull a sample of flagged and unflagged answers each week and label them. If many wrong answers have low entropy the model is consistently wrong on that topic and you need retrieval or fine-tuning rather than a better threshold.

### 13.3 Monitoring

Track the share of requests above each threshold and the AUROC on a fresh labelled sample. A sudden jump in high uncertainty requests usually means new user topics or a model change.

### 13.4 Logging

Log the question and the scores and the cluster sizes and the final route. For flagged requests also log the raw samples. Mask personal data before logging.

### 13.5 Privacy and abuse

Extra samples mean extra copies of user data sent to the model provider so the same data handling rules apply to them. Also note that attackers can probe a system to learn which topics trigger fallback. Do not expose raw uncertainty scores in public responses.

### 13.6 Cost optimization

Run the expensive sampling check only on borderline or high-risk traffic. Use a smaller cheaper model to generate the extra samples when the main model is large. Stop early once samples agree.

---

## 14. Summary

### 14.1 Key takeaways

- Uncertainty estimation measures doubt for one specific input rather than on average.
- Aleatoric uncertainty comes from ambiguous data and epistemic uncertainty comes from missing knowledge.
- For LLMs the main tools are token log probabilities and sampling with semantic entropy.
- Low uncertainty means the model is consistent. It does not guarantee the model is correct.

### 14.2 Important points to remember

- Normalise answers by meaning before measuring disagreement.
- Tune thresholds on labelled data and re-tune after model changes.
- The next lesson covers Fallback Strategies which decide what the system does when uncertainty is high.

### 14.3 Quick revision

Uncertainty Estimation turns a model's doubt about one input into a number such as entropy over sampled answers or mean token probability. Ensembles split that doubt into aleatoric and epistemic parts. The next lesson covers Fallback Strategies which decide what the system should do when that number says the model does not know.

