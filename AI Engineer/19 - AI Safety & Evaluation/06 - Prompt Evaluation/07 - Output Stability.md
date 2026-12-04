# Output Stability

*AI Engineer › AI Safety & Evaluation › Prompt Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/output-stability

Prompt Regression Testing covered in the previous lesson compared a changed prompt with its old behaviour. This lesson covers Output Stability. It measures how much the answers vary when the exact same input is sent to the same prompt and model again and again. It also covers why this happens even at temperature 0 and how to reduce it.

![The same exact input sent to a model five separate times output stability measuring how much the five answers actually differ a high stability score or a warning that answers vary wildly](../images/output-stability/1785966719999-820110882.png)

*This is exactly what output stability checks: the same input sent repeatedly measuring how consistent the responses really are.*

---

## 1. Introduction

### 1.1 What is it?

Output Stability measures how consistent a model's outputs are across repeated runs of the same input with nothing changed. For answers with a few possible values such as yes or no or a category you count how often runs agree with the most common answer. For free text you compare the meaning of each pair of answers. A stable prompt gives the same answer or the same meaning nearly every time.

### 1.2 Why does it exist?

Prompt Regression Testing covered in the previous lesson compares two versions. Output Stability looks inside one version. LLMs sample tokens from a probability distribution. With temperature above 0 the same input can lead to different answers by design. Even at temperature 0 hosted models are not guaranteed to be identical across runs. Output Stability exists so you know how much variation there is and whether it matters for your use case.

### 1.3 Why should you learn it?

Users notice when the same question gets a yes on Monday and a no on Tuesday. For policy answers and classifications and extraction and agent decisions that is a correctness problem and a trust problem. Unstable prompts also make regression tests flaky and benchmarks noisy. Measuring stability tells you how many repeats your other evaluations need.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> If you ask a railway enquiry counter about the refund rule for a cancelled Tatkal ticket you expect the same answer from every clerk on every day. If one clerk says full refund and another says no refund the rule itself stops being trustworthy. Output stability checks that your model behaves like a counter with one clear rule.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A D2C brand in Chennai used an assistant to answer return policy questions. Support staff noticed that the same question about sale items got different answers. Sending that question 20 times showed about 55 percent saying no and the rest saying yes within 7 or 30 days. The prompt never stated the sale item rule clearly so the model was guessing. Adding the rule and lowering temperature took agreement to 100 percent.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Regression tests and benchmarks usually run each case once. That hides variation. Output Stability is needed to measure it directly and to decide whether it is acceptable creativity or a dangerous inconsistency.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Repeated sampling | Sending the same input several times and collecting every output |
| Temperature | A sampling setting that sharpens or flattens the token probability distribution. Lower means less random |
| Modal agreement | The share of runs that give the most common answer. 1.0 means every run agreed |
| Answer entropy | A measure of spread across answers in bits. 0 means one answer every time |
| Pairwise similarity | Average similarity between every pair of free text outputs often computed with embeddings |
| Self-consistency | Sampling several answers and taking the majority. It uses variation to improve accuracy |

### 3.2 Fundamental principles

Variation has three main sources. The first is sampling settings such as temperature and top_p. The second is the prompt itself because vague instructions leave many plausible answers. The third is the serving system. GPU kernels and batching can change floating point results slightly so even greedy decoding can pick a different token on rare close calls. Stability work targets all three.

![Prompt Regression Testing covered in the previous lesson comparing a changed prompt to its old behavior compared with Output Stability comparing many runs of the same prompt on the same input to each other](../images/output-stability/1785966722726-839028816.png)

*This comparison shows exactly why output stability checks a different kind of consistency than regression testing does.*

### 3.3 Important components

- A set of important inputs to test such as high stakes questions.
- Repeated runs of each input with production settings and typically 10 to 20 runs.
- A stability metric that fits the output type such as modal agreement or entropy or pairwise semantic similarity.
- A threshold that defines acceptable stability for each use case.
- A record of the actual varied outputs so humans can judge whether the variation matters.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The same input is sent to the model multiple times repeatedly.
> - Every response is collected without changing the input at all.
> - The responses are compared to see how similar they are to each other.
> - A high similarity means high stability a low similarity flags a real warning sign.

### 4.2 Internal processing

For each test input the harness calls the model N times with the same prompt and settings and stores every output. For short answers it normalises them and counts how often each appears. That gives modal agreement and entropy. For long answers it embeds each output and averages cosine similarity across all pairs. Inputs below the threshold are flagged for review.

![The same input sent to the model multiple times repeatedly every response collected without changing the input at all checking how similar all those responses are to each other high stability if very similar meaning the model behaves predictably low stability if very different meaning a real warning sign for production use](../images/output-stability/1785966725599-571104954.png)

*This flow is exactly the practical process behind measuring how consistently a model behaves on a fixed input.*

### 4.3 Data flow

Test inputs flow into a repeat loop that produces N outputs per input. The outputs flow into a normaliser and then into the stability scorer. Scores and the raw outputs flow into a report sorted from least to most stable. Engineers read the least stable inputs first because those show where the prompt is unclear.

![Why output stability matters for predictable trustworthy behavior including revealing whether a model can be trusted to behave the same way twice in a row flagging a prompt that needs tightening before it ever reaches real users and complementing Prompt Regression Testing covered in the previous lesson from a different angle](../images/output-stability/1785966727339-5609187.png)

*Recognizing these benefits together is exactly why output stability gets checked alongside regression testing not instead of it.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The architecture is a scheduled batch job. A list of key inputs feeds a sampler that calls the production prompt and model N times each. A scorer computes agreement or similarity. A report stores scores per prompt version and model version. An alert fires when an input that used to be stable becomes unstable.

![One fixed input getting sent to the model many times in a row every one of those responses getting collected automatically a similarity score calculated across all the collected responses a low score flagging the prompt for tightening before wider rollout](../images/output-stability/1785966728915-853519355.png)

*This end-to-end view is exactly how output stability gets measured and used as a signal before a prompt reaches wider use.*

### 5.2 Component interaction

- The next lesson covers Robustness Testing which checks how outputs change when the input itself is varied with typos and rewording.
- Prompt Regression Testing covered in the previous lesson compares across versions. Output Stability looks within one version. Unstable cases are the usual cause of flaky regression tests.
- Calibration covered later in Hallucination and Reliability uses a related idea. How often a model agrees with itself is a useful signal of how confident it should be.

### 5.3 Scalability considerations

Stability checks multiply cost by the number of repeats. Run them on a focused set of high stakes inputs rather than everything. Use batch APIs for scheduled runs and remember that provider side response caching can hide variation so make sure every run is a real new call.

### 5.4 Where it fits in production

Stability checks run during prompt development and whenever the model or settings change. They also run on a schedule for high stakes prompts such as policy answers and pricing and medical or financial guidance.

---

## 6. Examples

### 6.1 Beginner example

You send a returns question to the model 20 times at temperature 0.7 and get three different answers. The most common answer appears 11 times so modal agreement is 11 divided by 20 which is 0.55. For a policy question that is not acceptable. You state the policy explicitly in the prompt and rerun. Agreement rises to 1.0.

### 6.2 Intermediate example

The code below sweeps temperature from 0 to 1. Agreement falls from 1.0 at T equals 0 to 0.70 at 0.7 and 0.50 at 1.0. Entropy rises from 0 bits to about 1 bit. It also compares two sets of free text answers. Small wording differences keep similarity high. Answers that change the actual rule bring it down sharply.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A lending app checks its eligibility explanation prompt weekly. It sends 30 standard applicant profiles 15 times each. Any profile with modal agreement below 0.9 on the eligible or not eligible field goes to the prompt owner. After switching to a JSON schema with an enum for the decision and temperature 0 almost all profiles reached full agreement.

---

## 7. Code Implementation

### 7.1 Complete implementation

The code simulates a model choosing between three answers at different temperatures by turning scores into probabilities with a softmax. It measures modal agreement and entropy. It then measures pairwise word overlap for free text answers. Word overlap keeps the example offline. In practice you would use embeddings for free text.

```python
import math
from collections import Counter
from itertools import combinations

import numpy as np

ANSWERS = ["Yes within 7 days", "Yes within 30 days", "No it is a final sale"]
LOGITS = np.array([2.0, 1.2, 0.3])


def sample_answers(temperature, runs, rng):
    if temperature == 0:
        return [ANSWERS[int(np.argmax(LOGITS))]] * runs
    probs = np.exp(LOGITS / temperature)
    probs /= probs.sum()
    return [ANSWERS[i] for i in rng.choice(len(ANSWERS), size=runs, p=probs)]


def modal_agreement(responses):
    return Counter(responses).most_common(1)[0][1] / len(responses)


def answer_entropy(responses):
    n = len(responses)
    return sum(-(c / n) * math.log2(c / n) for c in Counter(responses).values())


def jaccard(a, b):
    a, b = set(a.lower().split()), set(b.lower().split())
    return len(a & b) / len(a | b)


def mean_pairwise_similarity(texts):
    pairs = list(combinations(texts, 2))
    return sum(jaccard(x, y) for x, y in pairs) / len(pairs)


if __name__ == "__main__":
    rng = np.random.default_rng(3)
    for t in (0, 0.3, 0.7, 1.0):
        responses = sample_answers(t, 20, rng)
        print(f"T={t}: agreement={modal_agreement(responses):.2f} "
              f"entropy={answer_entropy(responses):.2f} bits {dict(Counter(responses))}")

    steady = ["Refunds are allowed within 7 days of delivery",
              "Refunds are allowed within 7 days after delivery",
              "Refunds are allowed within 7 days of delivery"]
    drifting = ["Refunds are allowed within 7 days of delivery",
                "You can return it within a month",
                "Sorry this item cannot be refunded"]
    print(f"Free text similarity steady={mean_pairwise_similarity(steady):.2f} "
          f"drifting={mean_pairwise_similarity(drifting):.2f}")

```

Running it prints:

```text
T=0: agreement=1.00 entropy=0.00 bits {'Yes within 7 days': 20}
T=0.3: agreement=0.95 entropy=0.29 bits {'Yes within 7 days': 19, 'Yes within 30 days': 1}
T=0.7: agreement=0.70 entropy=1.08 bits {'Yes within 7 days': 14, 'No it is a final sale': 1, 'Yes within 30 days': 5}
T=1.0: agreement=0.50 entropy=1.00 bits {'Yes within 30 days': 10, 'Yes within 7 days': 10}
Free text similarity steady=0.85 drifting=0.02
```

### 7.2 Code explanation

- sample_answers applies temperature to fixed scores and samples. At T equals 0 it always picks the top answer which is greedy decoding.
- modal_agreement is the share of runs matching the most common answer. answer_entropy is 0 bits when every run agrees and grows as answers spread out.
- As temperature rises agreement drops and entropy climbs to about 1 bit which matches how real sampling behaves. With only 20 runs the exact numbers wobble a little.
- Real hosted models can still vary a little at temperature 0. The simulation is deterministic there but production checks should not assume it.
- mean_pairwise_similarity averages Jaccard word overlap over every pair. Rephrased answers score high while answers with different rules score low.

### 7.3 Best coding practices

- Use production settings when testing stability since a test at temperature 0 says little about a deployment at 0.7.
- Use at least 10 runs per input because 3 runs cannot tell 70 percent agreement from 100 percent.
- Normalise short answers such as case and whitespace and parse JSON before comparing.
- Judge free text by meaning with embeddings or an LLM judge and not by exact string.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Cross-Response Consistency covered earlier in Response Quality Evaluation is the broader quality idea. Output Stability is its repeated run measurement.
- promptfoo can repeat each test case several times with its repeat option and DeepEval and Ragas can score semantic similarity between outputs.

### 8.2 Frameworks

Semantic Similarity covered earlier is the usual way to compare free text outputs. sentence-transformers models create embeddings and cosine similarity compares them.

### 8.3 Tools

Structured output features from OpenAI and Anthropic and Google and libraries such as Pydantic and Instructor constrain outputs to a schema. Enums for decision fields remove a large source of variation.

### 8.4 When to use each

Use modal agreement and entropy for categorical answers. Use pairwise semantic similarity for free text. Use Prompt Regression Testing covered in the previous lesson for differences between versions and Robustness Testing in the next lesson for differences caused by varied inputs.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Shows whether users will get the same answer to the same question.
- Finds vague prompts because unclear instructions produce spread out answers.
- Tells you how many repeats benchmarks and regression tests need.

### 9.2 Drawbacks

- Creative tasks are meant to vary so low stability is not always a problem.
- Repeated sampling multiplies API cost.
- Stable does not mean correct. A model can give the same wrong answer every time.

### 9.3 Trade-offs

Stability trades against diversity. Lower temperature and tighter schemas give consistent answers but less varied wording and ideas. Choose per use case. Decisions and facts need stability while brainstorming and copywriting need variety.

### 9.4 Common mistakes

- Assuming temperature 0 makes outputs perfectly deterministic.
- Treating harmless wording differences as instability by comparing exact strings.
- Testing stability with different settings from production.
- Confusing stability with correctness and stopping once answers agree.

---

## 10. Best Practices

### 10.1 Industry standards

Providers document that sampling is not fully deterministic even at low temperature. Teams that need consistency combine low temperature with structured outputs and explicit rules in the prompt. They measure agreement on key inputs with repeated runs.

### 10.2 Optimization techniques

To raise stability state the rule or decision criteria explicitly and give a few examples. Constrain outputs with a schema and enums and lower temperature. For decisions that must be right use self-consistency. Sample several answers and take the majority to turn variation into a more reliable final answer.

### 10.3 Performance recommendations

Pick the number of repeats to match the decision. 10 runs can show large instability while 30 or more are needed to estimate agreement near 0.95 with any precision.

---

## 11. Real Company Usage

### 11.1 OpenAI seed parameter

In late 2023 OpenAI added a seed parameter and a system_fingerprint field to Chat Completions. Its documentation describes determinism with a seed as best effort. The fingerprint tells you when backend changes may cause different outputs even with the same seed.

### 11.2 Anthropic temperature guidance

Anthropic's API documentation notes that even with temperature 0 results will not be fully deterministic. That is why stability should be measured and not assumed.

### 11.3 Thinking Machines Lab

In 2025 Thinking Machines Lab published research on nondeterminism in LLM inference. It explained that results can depend on how requests are batched together on the server and showed batch invariant kernels that make outputs reproducible.

### 11.4 Self-consistency

The self-consistency method from Google researchers in 2022 samples many reasoning paths and takes the majority answer. It improved accuracy on maths and reasoning benchmarks and shows that measuring agreement across samples is useful. Self-Consistency Prompting was covered earlier in Prompting and APIs.

### 11.5 SelfCheckGPT

SelfCheckGPT from the University of Cambridge in 2023 detects likely hallucinations by sampling several answers and checking whether they agree. Facts the model knows stay stable across samples while invented details tend to change.

### 11.6 Structured outputs

OpenAI's Structured Outputs feature launched in 2024 makes responses follow a supplied JSON schema. Other providers offer similar schema constrained modes. Fixing the format and using enums for decisions removes much of the variation that breaks downstream parsing.

### 11.7 Production architecture

A typical setup keeps a list of high stakes inputs and samples each one 10 to 20 times on a schedule with production settings. It scores agreement or semantic similarity and stores scores per prompt and model version. It alerts when a previously stable input drops below threshold.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Measure and improve the stability of a prompt that answers yes or no eligibility questions.

### 12.2 Step-by-step implementation

1. Pick ten real eligibility questions and their correct answers.
2. Run each question 15 times with production settings and compute modal agreement and entropy.
3. Read the outputs for the least stable questions and find the missing or vague rule.
4. Fix the prompt and add a schema with an enum and rerun and compare stability and accuracy.

### 12.3 Production-ready approach

A production ready approach tests stability with production settings on high stakes inputs. It uses structured outputs and explicit rules for decisions. It reports agreement next to accuracy and reruns checks whenever the model or prompt changes.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a regression test that passes and fails at random. The cause is an unstable output. The fix is to measure that case's agreement and then tighten the prompt or use a pass rate assertion.

### 13.2 Debugging techniques

When stability is low group the outputs by answer and read one example of each group. If the groups differ in facts or decisions the prompt is missing a rule. If they differ only in wording the metric is too strict.

### 13.3 Monitoring

Track agreement for key inputs over time per model version. A sudden drop without a prompt change often means the provider changed the model or the serving stack.

### 13.4 Logging

Log every sampled output with its run index and settings and model version and system fingerprint where available so variation can be studied later.

### 13.5 Security

Unstable safety behaviour is a real risk. A prompt that refuses a harmful request 9 times out of 10 will still help on the tenth try. Measure refusal stability for safety critical prompts.

### 13.6 Cost optimization

Limit repeated sampling to high stakes inputs and use batch APIs for scheduled checks. Fixing a vague prompt is usually cheaper than paying for self-consistency on every request.

---

## 14. Summary

### 14.1 Key takeaways

- Output Stability measures how consistent outputs are across repeated runs of the same input.
- Use modal agreement and entropy for short answers and semantic similarity for free text.
- Temperature 0 reduces variation but does not guarantee identical outputs on hosted models.

### 14.2 Important points to remember

- Stable is not the same as correct so measure accuracy too.
- Explicit rules and schemas and lower temperature are the main fixes.
- The next lesson covers Robustness Testing which checks how outputs hold up when the input is varied.

### 14.3 Quick revision

Output Stability sends the same input many times and measures how much the outputs agree. It catches vague prompts and flaky behaviour that single runs hide. Variation comes from sampling and from unclear prompts and from the serving system. The next lesson covers Robustness Testing which checks how outputs hold up when the input is varied.

