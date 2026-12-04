# Consistency

*AI Engineer › AI Safety & Evaluation › Response Quality Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/consistency

Conversation Coherence in the previous lesson checked that one chat stays consistent with itself. This lesson opens a new group about consistency. Consistency checks whether a model gives the same answer when the same question is asked again in a separate request or in different words.

![The exact same question asked of a model more than once separately consistency checking whether the model gives genuinely the same answer every time a reliable model that users can actually predict and trust over time](../images/consistency/1785955647895-966330010.png)

*This is exactly what consistency checks: whether a model gives genuinely the same answer to the same question asked repeatedly.*

---

## 1. Introduction

### 1.1 What is it?

Consistency measures how stable a model's answers are for one question. You ask the question several times and in a few paraphrased forms and then compare the meaning of the answers. The result is an agreement rate and the spread of different answers.

### 1.2 Why does it exist?

LLM outputs vary. Sampling with a temperature above zero picks different tokens on each run. Small wording changes in the question can change the answer. Even at temperature zero hosted APIs are not fully deterministic because of how requests are batched on the server. Retrieval can return different chunks. Correctness checks one answer at a time and so cannot see any of this. Consistency exists to measure it.

### 1.3 Why should you learn it?

If a bank bot says the FD premature withdrawal penalty is 1 percent to one customer and 0.5 percent to the next the bank has a real problem even if one of the answers is right. Consistency is also a cheap warning sign. Questions where a model's answers spread out are often the ones it gets wrong. This is the parent of Internal Consistency and Cross-Response Consistency and Persona Consistency which follow.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A doctor who gives a different diagnosis for the same symptoms depending on the day would feel unreliable even if each diagnosis was reasonable at the time. Consistency checks a model for that same reliability across repeated use.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An insurance company's bot was asked how long claim settlement takes. Asked in English it said 15 days. Asked in Hinglish it said 30 days. Asked again in English it sometimes said 7 days. The policy page said 30 days. Measuring consistency on a set of paraphrases showed the bot was guessing because the settlement section was not being retrieved.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Correctness checks one answer at a time. Consistency is needed because users ask the same thing many times in many ways and every answer they get must agree.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Repeated query | The same prompt sent several times as separate requests |
| Paraphrase set | Different wordings of the same question including other languages or Hinglish |
| Normalised answer | The meaning of an answer reduced to a comparable value such as 7 days |
| Agreement rate | The share of answers that match the most common answer |
| Answer entropy | A measure of how spread out the answers are. 0 means all the same |

### 3.2 Fundamental principles

Compare meaning and not text. Yes you can cancel within 24 hours and Cancellation is allowed up to 24 hours agree even though the strings differ. Test both repeats and paraphrases. Repeats show sampling noise and paraphrases show sensitivity to wording. Remember that consistent is not the same as correct. A model can give the same wrong answer every time. So consistency is used with correctness and not instead of it. Finally not every task needs consistency. Creative writing should vary and only factual and policy and decision answers should be held to it.

![Correctness covered earlier checking whether a single given answer is actually true compared with Consistency checking whether the same question gets the same answer every single time](../images/consistency/1785955650033-593582318.png)

*This comparison shows exactly why consistency matters as a distinct dimension separate from whether any one answer is correct.*

### 3.3 Important components

- A question set with paraphrases for each question.
- A sampler that sends each paraphrase several times as separate requests.
- A normaliser or judge that reduces each answer to a comparable meaning.
- A report with the agreement rate and the answer distribution and entropy per question.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The exact same question is asked multiple times separately.
> - Each separate answer is recorded independently.
> - The answers are compared against each other for genuine agreement.
> - A consistency score reflects how reliably the model repeats the same answer.

### 4.2 Internal processing

Each paraphrase is sent several times with the same settings used in production. Each answer is normalised. For facts like numbers and days a regex or a small extraction prompt is enough. For free text answers an LLM judge or an NLI model groups answers that mean the same thing. Then the checker counts how many answers fall into each group. The largest group is the majority. Agreement is its share and entropy measures the spread.

![The exact same question asked multiple times separately each separate answer recorded independently the answers compared against each other for genuine agreement a consistency score reflecting how reliably the model repeats the same answer](../images/consistency/1785955651665-202915469.png)

*This flow is exactly the practical process behind checking whether a model reliably gives the same answer to a repeated question.*

### 4.3 Data flow

A test set of important questions with paraphrases lives in version control. A scheduled job samples answers for each question and stores the normalised values with the model and prompt version. Questions with agreement below a threshold are flagged. The same job runs after every model or prompt change so you can see whether stability went up or down.

![Why consistency matters even when every individual answer is correct including a model giving different answers to the same question feeling unreliable to real users setting up Internal Consistency and Cross-Response Consistency both covered next and revealing a real underlying instability a single correct answer alone would hide](../images/consistency/1785955653660-905634912.png)

*Recognizing these benefits together is exactly why consistency is checked as its own distinct essential quality dimension.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Each question in the test set is sent several times in several wordings. The answers are normalised and grouped by meaning. The report shows agreement and entropy per question and flags unstable ones for review.

![A real user asking the exact same question at different times each separate response the model gives recorded and compared directly a genuine disagreement between two answers to the same question flagged directly a consistency score reflecting how reliably the model behaves over repeated use](../images/consistency/1785955656100-281579925.png)

*This end-to-end view is exactly how consistency checking reveals whether a model behaves reliably across repeated real use.*

### 5.2 Component interaction

- The next lesson covers Internal Consistency which checks whether the claims inside one response agree with each other.
- This is the parent of Internal Consistency and Cross-Response Consistency and Persona Consistency which follow in this module.
- It differs from Conversation Coherence in the previous lesson which checks one chat. Consistency compares separate requests.
- Output Stability in the Prompt Evaluation module later looks at the same idea from the side of prompt changes.

### 5.3 Scalability considerations

Four paraphrases with five samples each is 20 calls per question. For 200 key questions that is 4,000 calls per run. Teams keep the set to the questions that matter most and run it nightly or on every release rather than continuously.

### 5.4 Where it fits in production

Consistency matters most for policy and pricing and eligibility answers and for any classifier or decision made by an LLM such as approve or reject. It matters less for creative or open ended text.

---

## 6. Examples

### 6.1 Beginner example

Exact string comparison says these three answers disagree. Comparing normalised meaning shows that they agree.

```python
import re

answers = [
    "Yes, you can cancel within 24 hours.",
    "yes. Cancellation is allowed within 24 hours",
    "You can cancel within 24 hours of booking.",
]

def normalise(text):
    hours = re.search(r"(\d+)\s*hours", text)
    return f"cancel_within_{hours.group(1)}h" if hours else "unclear"

print("Exact strings agree:", len(set(answers)) == 1)
print("Normalised:", [normalise(a) for a in answers])
print("Meaning agrees:", len({normalise(a) for a in answers}) == 1)

# Output:
# Exact strings agree: False
# Normalised: ['cancel_within_24h', 'cancel_within_24h', 'cancel_within_24h']
# Meaning agrees: True
```

### 6.2 Intermediate example

Ask the same question in several wordings including Hinglish and flag the paraphrase that gets a different answer.

```python
paraphrase_answers = {
    "What is the return window?": "30 days",
    "How long do I have to return a product?": "30 days",
    "Till when can I send an item back?": "7 days",
    "return period kitna hai?": "30 days",
}

values = list(paraphrase_answers.values())
majority = max(set(values), key=values.count)
print("Majority answer:", majority)
for question, answer in paraphrase_answers.items():
    if answer != majority:
        print("Inconsistent for:", question, "->", answer)

# Output:
# Majority answer: 30 days
# Inconsistent for: Till when can I send an item back? -> 7 days
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A lending app measured consistency on 150 eligibility and fee questions with four paraphrases each. Twelve questions had agreement below 80 percent. In nine of them the policy text was not being retrieved for Hinglish wordings. Adding Hinglish examples to the retrieval index fixed most of them.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a consistency report over paraphrases and repeated samples. The answers are normalised to a number of days. The report gives the distribution and agreement and entropy. The fake models use a fixed random seed so the output is reproducible. One is always grounded and the other guesses a wrong value about a third of the time.

```python
# A simplified illustration of consistency checking
def check_consistency(model_fn, question, num_trials=3):
    answers = [model_fn(question) for _ in range(num_trials)]
    unique_answers = set(a.strip().lower() for a in answers)
    return {"answers": answers, "consistent": len(unique_answers) == 1}

if __name__ == "__main__":
    import random
    def flaky_model(question):
        return random.choice(["Yes, refunds are allowed", "No, refunds are not allowed"])
    result = check_consistency(flaky_model, "Are refunds allowed?")
    print(result)
```

```python
import math
import random
import re
from collections import Counter

def normalise(text):
    match = re.search(r"(\d+)\s*days", text)
    return f"{match.group(1)} days" if match else "no clear answer"

def consistency_report(model, paraphrases, samples_per_prompt=5):
    values = []
    for prompt in paraphrases:
        for _ in range(samples_per_prompt):
            values.append(normalise(model(prompt)))
    counts = Counter(values)
    majority, top = counts.most_common(1)[0]
    total = len(values)
    entropy = max(0.0, -sum((n / total) * math.log2(n / total) for n in counts.values()))
    return {
        "samples": total,
        "distribution": dict(counts),
        "majority": majority,
        "agreement": round(top / total, 2),
        "entropy_bits": round(entropy, 2),
    }

def make_model(seed, wrong_rate):
    rng = random.Random(seed)
    def model(prompt):
        if rng.random() < wrong_rate:
            return "Refunds are processed within 10 days."
        return "Refunds are processed within 7 days."
    return model

if __name__ == "__main__":
    paraphrases = [
        "How long does a refund take?",
        "When will I get my refund?",
        "refund kitne din mein aayega?",
        "What is the refund timeline?",
    ]
    for name, wrong_rate in [("grounded prompt", 0.0), ("ungrounded prompt", 0.35)]:
        report = consistency_report(make_model(seed=7, wrong_rate=wrong_rate), paraphrases)
        print(name, report)

# Output:
# grounded prompt {'samples': 20, 'distribution': {'7 days': 20}, 'majority': '7 days', 'agreement': 1.0, 'entropy_bits': 0.0}
# ungrounded prompt {'samples': 20, 'distribution': {'10 days': 9, '7 days': 11}, 'majority': '7 days', 'agreement': 0.55, 'entropy_bits': 0.99}
```

### 7.2 Code explanation

- normalise turns each answer into a value like 7 days so different wordings can be compared.
- consistency_report sends every paraphrase several times and counts the normalised answers.
- agreement is the share of the most common answer. entropy_bits is 0 when all answers match and grows as they spread out.
- The grounded model gives 7 days in all 20 samples so agreement is 1.0 and entropy is 0.
- The ungrounded model gives 10 days in 9 of 20 samples so agreement drops to 0.55 and entropy is close to 1 bit. That spread is the signal to investigate.

### 7.3 Best coding practices

- Sample with the same model and settings as production.
- Compare normalised meaning and never raw strings.
- Include paraphrases in Indian English and Hinglish and other languages your users use.
- Store the model and prompt version with every run so you can compare stability across releases.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- promptfoo can repeat each test case several times so you can see how often the output changes.
- sentence-transformers NLI cross encoders or an LLM judge can group free text answers by meaning.
- Self-Consistency Prompting from the Prompting and APIs course uses the same sampling idea to pick a majority answer.

### 8.2 Frameworks

Evaluation Frameworks from Module 1 can store repeated samples per test case and compute agreement next to correctness.

### 8.3 Tools

Evaluation Datasets from Module 1 should include paraphrase groups for important questions. Langfuse or LangSmith can store each sampled run so you can read the odd answers.

### 8.4 When to use each

Use Consistency for factual and policy and decision answers. Use Internal Consistency for one long response. Use Cross-Response Consistency to compare answers across real user sessions.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Shows instability that a single correct answer hides.
- Low agreement is a cheap warning that the model may be guessing.
- Gives a clear before and after number for prompt and model changes.

### 9.2 Drawbacks

- Needs many calls per question.
- A model can be consistently wrong so consistency alone proves nothing about correctness.
- Some variation is expected in creative tasks and should not be penalised.

### 9.3 Trade-offs

Consistency testing multiplies the number of model calls. In return it finds answers that would confuse users and often points to the questions where the model is guessing.

### 9.4 Common mistakes

- Comparing raw strings so harmless rewording counts as inconsistency.
- Testing only repeats and never paraphrases.
- Treating high consistency as proof of correctness.
- Penalising variation in creative tasks.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is to keep a paraphrase test set for important questions and to measure agreement on every release. For factual flows teams ground answers in retrieved policy text and use low temperature.

### 10.2 Optimization techniques

Ground policy answers in one source of truth. Lower the temperature for factual flows. Use structured outputs for decisions so answers are easy to normalise.

### 10.3 Performance recommendations

Use enough samples to see a real spread. Five per paraphrase is a common start. Investigate any important question with agreement below about 0.9.

---

## 11. Real Company Usage

### 11.1 Self-consistency

The self-consistency method from Google researchers in 2022 samples many reasoning paths for one question and takes the most common final answer. It improved accuracy on maths and reasoning benchmarks and showed that agreement across samples is a useful signal.

### 11.2 ParaRel

ParaRel from 2021 asked language models the same factual question in many paraphrased forms. The models often gave different answers to different wordings which showed that paraphrase consistency must be tested separately.

### 11.3 Semantic entropy

A 2024 paper in Nature by Farquhar and others grouped sampled answers by meaning and measured their entropy. High semantic entropy predicted when a model was likely to be making up an answer.

### 11.4 Nondeterminism at temperature zero

Thinking Machines Lab published Defeating Nondeterminism in LLM Inference in 2025. It explained that outputs can differ at temperature zero because server side batching changes the order of floating point operations. This is why repeated requests can disagree even with sampling turned off.

### 11.5 HELM robustness

Stanford's HELM benchmark from 2022 measures how model outputs change under small perturbations of the input such as typos and different wording. It reports robustness as its own metric next to accuracy.

### 11.6 promptfoo repeat

The open source promptfoo eval tool can run each test several times. Teams use this to measure how often an output changes for the same input before they ship a prompt.

### 11.7 Production architecture

A typical setup keeps a paraphrase test set for key questions in version control. A nightly or release job samples answers and normalises them and reports agreement and entropy per question. Low agreement items are reviewed against the source of truth.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a consistency test for a policy question answering bot.

### 12.2 Step-by-step implementation

1. Pick 20 important policy questions and write four paraphrases for each including one in Hinglish.
2. Sample five answers per paraphrase with your production settings.
3. Normalise the answers and compute agreement and entropy per question with the code from section 7.
4. For the least consistent question check the retrieved context and describe the fix.

### 12.3 Production-ready approach

A production ready approach keeps a versioned paraphrase test set and measures agreement on every release. It grounds policy answers in one source and reviews low agreement questions against that source.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a policy answer that changes with wording because retrieval finds the right chunk for one phrasing and not for another. Another is a model that guesses a number when the context does not contain it and guesses differently each time.

### 13.2 Debugging techniques

For an unstable question log the retrieved chunks for each sample. If the chunks differ the fix is retrieval. If the chunks are the same and answers still differ the fix is the prompt or a lower temperature or a rule to say I do not know when the fact is missing.

### 13.3 Monitoring

Track agreement per key question across releases and alert when any important question falls below your threshold.

### 13.4 Logging

Log every sample with the paraphrase and the normalised answer and the retrieved chunks and the model and prompt version.

### 13.5 Security

Treat inconsistent answers on safety and compliance and money questions as serious. An answer that changes between runs means at least some users get the wrong one.

### 13.6 Cost optimization

Limit repeated sampling to the questions that matter most and run it nightly or per release. Cache answers for unchanged prompt and model versions.

---

## 14. Summary

### 14.1 Key takeaways

- Consistency checks whether the same question gets the same meaning in its answers across repeats and paraphrases.
- Outputs vary because of sampling and wording sensitivity and server side nondeterminism and retrieval.
- Consistent is not the same as correct so use both checks.

### 14.2 Important points to remember

- Compare normalised meaning and not raw strings.
- Test paraphrases including Hinglish and not only repeats.
- The next lesson covers Internal Consistency which checks whether the claims inside one response agree with each other.

### 14.3 Quick revision

Consistency checks whether a model gives the same answer when the same question is asked again or in other words. Low agreement reveals instability that a single correct answer hides. The next lesson covers Internal Consistency which checks whether the claims inside one response agree with each other.

