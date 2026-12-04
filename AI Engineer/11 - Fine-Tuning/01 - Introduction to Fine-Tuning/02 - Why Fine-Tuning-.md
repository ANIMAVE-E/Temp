# Why Fine-Tuning?

*AI Engineer › Fine-Tuning › Introduction to Fine-Tuning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/why-fine-tuning

The previous lesson covered what fine-tuning is adapting a pretrained model to a task. This lesson covers why fine-tuning matters and specifically when it is genuinely worth doing.

![A generic model with a broad but shallow fit compared with a fine-tuned model with a narrow but strong fit](../images/why-fine-tuning/1785845806113-534573550.png)

*This is exactly why fine-tuning matters: it trades some breadth for real strength on the specific task that actually matters.*

---

## 1. Introduction

### 1.1 What is it?

Why fine-tune is the question of what specific value fine-tuning adds beyond what a general pretrained model already gives you with a good prompt. The honest answer is that fine-tuning pays off for a handful of clear reasons. It teaches domain language and a consistent output format or tone. It lifts accuracy on a narrow repeated task. It also lets a small cheap model do a job that otherwise needs a large expensive one. It is a poor way to teach fast changing facts which is what RAG is for.

### 1.2 Why does it exist?

This question exists because fine-tuning has a real cost and it should only be used when that cost is genuinely justified.

### 1.3 Why should you learn it?

Knowing when fine-tuning is actually worth it prevents wasted effort on a technique that is not always the right tool.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A general practitioner doctor can treat many common conditions well but a patient with a rare specific condition benefits far more from a specialist. Fine-tuning creates that same kind of specialist out of a general purpose model.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A general model might answer customer questions reasonably well but keep missing company specific terms and policies. Fine-tuning can fix this by training the model on many examples of the right behaviour. It is worth doing only when that gap is measured and the fix pays for itself.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The previous lesson explained how fine-tuning works. This lesson explains when that mechanism is the right tool and when a better prompt or RAG would do the job for far less effort.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Domain gap | The difference between a general model's knowledge and a specific domain's needs |
| Evaluation set | A fixed set of real questions with correct answers used to measure a model before and after any change |
| Measured gap | The difference between the accuracy you need and the accuracy you get today on the evaluation set |
| Consistency | How reliably a model follows a desired format tone or behavior |
| Task accuracy | How well a model performs on the specific task it needs to handle |
| Payback period | How many months of savings it takes to cover the one-time cost of fine-tuning |

### 3.2 Fundamental principles

A generic model gives a broad but shallow fit across many tasks. A fine-tuned model trades some of that breadth for a much stronger fit on one specific task.

### 3.3 Important components

- Domain specific language such as product names error codes or legal and medical terms.
- A consistent output format or tone such as always returning valid JSON with fixed keys.
- Better accuracy on a narrow repeated task such as tagging support tickets.
- Lower cost and latency because a fine-tuned small model can replace a large model with a long prompt.
- Not for facts that change often. Fresh facts belong in RAG where you can update them without retraining.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A business has a real need a general model does not fully meet.
> - The general model falls short in some specific identifiable way.
> - Fine-tuning closes that specific gap using targeted training data.
> - The resulting model now genuinely meets the real business need.

### 4.2 Internal processing

A business need shows where a general model falls short. Fine-tuning closes that specific gap and the result is a model that meets the need.

![A business need revealing where a general model falls short fine-tuning closing that gap and the model meeting the real need](../images/why-fine-tuning/1785845809773-990210149.png)

*This flow is exactly why fine-tuning is worth considering: it targets a specific identified gap rather than being applied blindly.*

### 4.3 Data flow

The cost of fine-tuning in data compute and time should always be weighed against its actual benefit in accuracy consistency or efficiency.

![Fine-tuning cost in data compute and time weighed against benefits like accuracy consistency and efficiency](../images/why-fine-tuning/1785845811370-517546868.png)

*This is exactly the judgment call at the center of deciding whether fine-tuning is worth it: comparing real cost against real benefit.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A general purpose model goes through fine-tuning gaining task specific strengths and is deployed for the specific business need.

![A general purpose model fine-tuned to gain task specific strengths deployed for a specific business need](../images/why-fine-tuning/1785845812892-446570402.png)

*This end-to-end view is exactly how the decision to fine-tune fits within the broader model development lifecycle covered throughout this course.*

### 5.2 Component interaction

- The next lesson covers pretraining versus fine-tuning seeing how the two stages actually differ.
- This connects directly to fine-tuning versus prompt engineering and fine-tuning versus RAG covered later in this module as alternative ways to close the same kind of gap.
- It also connects to when-to-fine-tune-and-when-not-to the final topic of this module that builds directly on this reasoning.

### 5.3 Scalability considerations

Account for how often the task or data will change. Every change in policy labels or format means collecting new examples and training again. If the content changes weekly keep it in a RAG index and fine-tune only the stable behaviour such as format and tone.

### 5.4 Where it fits in production

Production teams reach for fine-tuning specifically when a general model consistently and measurably falls short on a real task.

---

## 6. Examples

### 6.1 Beginner example

A general model often handles everyday questions but stumbles on a company's own product names and codes. The first step is to measure that. The snippet scores a small evaluation set by category and shows that the gap sits in product questions and not in general ones.

```python
from collections import defaultdict

eval_set = [
    {"category": "general", "question": "What is your return window?", "expected": "7 days", "model_answer": "7 days"},
    {"category": "general", "question": "Do you deliver on Sundays?", "expected": "yes", "model_answer": "yes"},
    {"category": "product", "question": "Which plan includes TurboSync?", "expected": "Pro", "model_answer": "Basic"},
    {"category": "product", "question": "What does the code ERR-77 mean?", "expected": "payment gateway timeout", "model_answer": "unknown error"},
    {"category": "product", "question": "Is FlexiPay the same as EMI?", "expected": "yes", "model_answer": "no"},
    {"category": "product", "question": "What is TurboSync?", "expected": "cloud backup", "model_answer": "cloud backup"},
]

scores = defaultdict(list)
for row in eval_set:
    scores[row["category"]].append(row["expected"].lower() == row["model_answer"].lower())

for category, results in scores.items():
    print(f"{category:<8} accuracy {sum(results) / len(results):.0%} on {len(results)} questions")
```

```text
general  accuracy 100% on 2 questions
product  accuracy 25% on 4 questions
```

### 6.2 Intermediate example

Format problems are just as measurable. Here the model must return JSON with intent priority and reply keys. Counting how many outputs parse and contain all keys turns a vague complaint such as the model sometimes adds extra text into a number you can track before and after fine-tuning.

```python
import json

REQUIRED = {"intent", "priority", "reply"}
outputs = [
    '{"intent": "refund", "priority": "high", "reply": "We have started your refund."}',
    'Sure! Here is the JSON: {"intent": "delivery", "priority": "low", "reply": "Arriving today."}',
    '{"intent": "login", "reply": "Please reset your password."}',
    '{"intent": "refund", "priority": "medium", "reply": "Refund in 5 days."}',
]

def valid(text):
    try:
        data = json.loads(text)
    except json.JSONDecodeError:
        return False
    return REQUIRED <= data.keys()

ok = [valid(o) for o in outputs]
print(ok)
print(f"format consistency: {sum(ok) / len(ok):.0%}")
```

```text
[True, False, False, True]
format consistency: 50%
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Harvey worked with OpenAI on a model custom trained on case law because general models missed legal detail that lawyers needed. OpenAI reported that attorneys preferred the custom model's answers in 97 percent of comparisons with GPT-4.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a more complete decision helper. It starts from the best result that prompting or RAG already reach and refuses to fine-tune without enough labelled data. It then compares the monthly value of the errors fine-tuning would remove with the cost of training and retraining.

```python
from dataclasses import dataclass

@dataclass
class Case:
    name: str
    base_accuracy: float
    best_prompt_or_rag_accuracy: float
    expected_fine_tuned_accuracy: float
    required_accuracy: float
    requests_per_month: int
    cost_per_error_rupees: float
    labelled_examples: int
    one_time_cost_rupees: float
    retrain_every_months: int

def should_fine_tune(c, min_examples=500):
    start = max(c.base_accuracy, c.best_prompt_or_rag_accuracy)
    if start >= c.required_accuracy:
        return False, f"prompting or RAG already reaches {start:.0%}"
    if c.labelled_examples < min_examples:
        return False, f"only {c.labelled_examples} labelled examples, collect at least {min_examples} first"
    errors_saved = (c.expected_fine_tuned_accuracy - start) * c.requests_per_month
    monthly_value = errors_saved * c.cost_per_error_rupees
    monthly_cost = c.one_time_cost_rupees / c.retrain_every_months
    if monthly_value <= monthly_cost:
        return False, f"saves Rs {monthly_value:,.0f} a month but costs Rs {monthly_cost:,.0f} a month"
    return True, f"saves Rs {monthly_value:,.0f} a month against Rs {monthly_cost:,.0f} a month, payback in {c.one_time_cost_rupees / monthly_value:.1f} months"

cases = [
    Case("ticket tagging", 0.72, 0.80, 0.93, 0.90, 60000, 15, 4000, 300000, 6),
    Case("FAQ bot", 0.85, 0.94, 0.95, 0.90, 20000, 5, 3000, 200000, 6),
    Case("contract clause search", 0.60, 0.70, 0.88, 0.85, 3000, 40, 200, 250000, 12),
    Case("internal HR helper", 0.70, 0.78, 0.85, 0.85, 2000, 10, 1500, 400000, 3),
]
for c in cases:
    decision, reason = should_fine_tune(c)
    print(f"{c.name:<24} fine-tune={decision!s:<5} {reason}")
```

```text
ticket tagging           fine-tune=True  saves Rs 117,000 a month against Rs 50,000 a month, payback in 2.6 months
FAQ bot                  fine-tune=False prompting or RAG already reaches 94%
contract clause search   fine-tune=False only 200 labelled examples, collect at least 500 first
internal HR helper       fine-tune=False saves Rs 1,400 a month but costs Rs 133,333 a month
```

### 7.2 Code explanation

- start is the better of the plain model and the best prompt or RAG setup. Fine-tuning has to beat the cheapest option and not just the raw model.
- The FAQ bot is rejected because RAG already reaches 94 percent which is above the 90 percent target.
- Contract clause search is rejected for lack of data. 200 labelled examples are too few for a reliable fine-tune so the first job is labelling.
- Monthly cost spreads the one-time cost over the retraining interval. The HR helper changes every 3 months so its cost per month is far higher than the value it adds.
- Ticket tagging passes. It removes 7,800 errors a month at 15 rupees each and pays back its cost in about 2.6 months.

### 7.3 Best coding practices

- Always measure the actual gap a general model has before deciding to fine-tune.
- Compare against the best prompt and RAG setup and not against a bare model.
- Weigh fine-tuning cost against real expected business value not just intuition.
- Keep the evaluation set fixed so before and after numbers are comparable.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- EleutherAI's lm-evaluation-harness for standard benchmarks and promptfoo or OpenAI Evals for your own test cases.
- Hugging Face Transformers PEFT and TRL for the fine-tuning itself once it is justified.

### 8.2 Frameworks

Use your own evaluation set as the main benchmark. Public benchmarks show general ability but rarely match your exact task.

### 8.3 Tools

Estimate cost from your data size. Hosted fine-tuning services usually bill training by the number of tokens in the training file multiplied by the number of epochs. For self hosted training estimate GPU hours from a short trial run.

### 8.4 When to use each

Use prompting or RAG first for a quick fix and reserve fine-tuning for gaps that persist despite those simpler approaches.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Fine-tuning can close a real measurable performance gap that simpler techniques cannot.
- It can improve consistency and efficiency not just raw accuracy.

### 9.2 Drawbacks

- Fine-tuning without a clearly identified gap wastes real time and money.
- The benefit of fine-tuning can fade if the underlying task or data changes significantly.

### 9.3 Trade-offs

The decision to fine-tune trades upfront cost for a targeted lasting improvement on a specific well-understood gap.

### 9.4 Common mistakes

- Fine-tuning as a default first step instead of first trying simpler techniques like prompting.
- Not measuring the actual gap before deciding leading to an unjustified investment.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice measures a general model's gap first and only fine-tunes when that gap is real and persistent.

### 10.2 Optimization techniques

Try prompting and retrieval based approaches first since they are often cheaper and faster to test than fine-tuning.

### 10.3 Performance recommendations

Quantify the expected business value of closing a gap before committing resources to fine-tuning.

---

## 11. Real Company Usage

### 11.1 Google Med-PaLM 2

Google adapted its general PaLM 2 model to medicine with fine-tuning on medical question answering data. The result was Med-PaLM 2 which reached expert level scores on US medical licensing style questions where the general model fell short.

### 11.2 Harvey and OpenAI

Harvey and OpenAI built a custom trained model for case law research. Lawyers preferred its answers in 97 percent of comparisons with GPT-4 which shows the value of closing a real domain gap.

### 11.3 Indeed

Indeed fine-tuned GPT-3.5 Turbo to write the short explanations for its job recommendations. OpenAI's case study reports an 80 percent cut in prompt tokens which let Indeed scale to about 20 million messages a month.

### 11.4 Meta Code Llama

Meta built Code Llama by training Llama 2 further on a large amount of code. This closed the gap between a general model and a coding assistant without training a new model from scratch.

### 11.5 BloombergGPT

Bloomberg trained BloombergGPT a 50 billion parameter finance model from scratch in 2023. Later studies found that newer general models such as GPT-4 matched or beat it on many finance tasks. It is a reminder to measure the gap against the best general model before investing heavily.

### 11.6 OpenAI guidance

OpenAI's fine-tuning guide recommends trying prompt engineering first. It lists style and format reliability hard to describe skills and lower cost with smaller models as the main reasons to fine-tune.

### 11.7 Production architecture

A typical production decision to fine-tune follows a measured gap analysis not a default assumption that fine-tuning is always needed.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small decision helper that recommends fine-tuning only when a measured gap and its value justify the cost.

### 12.2 Step-by-step implementation

1. Define inputs for current accuracy required accuracy and fine-tuning cost.
2. Implement logic comparing the gap's value against the cost.
3. Test the decision helper against a few different scenarios.
4. Consider what other factors like data availability should also influence the decision.

### 12.3 Production-ready approach

A production-ready approach measures a real gap estimates fine-tuning cost accurately and only proceeds when the expected value clearly justifies it.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is fine-tuning based on a perceived gap without an evaluation set. Another is comparing the fine-tuned model against the bare base model instead of the best prompted version so the gain looks larger than it really is.

### 13.2 Debugging techniques

When a fine-tuning effort disappoints check whether the original gap was actually measured accurately before training began.

### 13.3 Monitoring

Track whether a fine-tuned model's real production performance actually matches the gap it was meant to close.

### 13.4 Logging

Log the original justification and measured gap behind each fine-tuning decision for future review.

### 13.5 Security

Check whether closing the gap needs sensitive data such as customer chats. If it does mask names phone numbers and account IDs before training because a fine-tuned model can repeat rare strings from its training data.

### 13.6 Cost optimization

Avoiding unjustified fine-tuning is itself one of the biggest cost optimizations available.

---

## 14. Summary

### 14.1 Key takeaways

- Fine-tuning is worth it when a general model has a real measured gap on a specific task.
- Its cost should always be weighed against the actual business value of closing that gap.
- Simpler techniques like prompting should usually be tried first.

### 14.2 Important points to remember

- Measure the gap before deciding to fine-tune do not assume it.
- Compare fine-tuning cost against real expected value.
- The next lesson covers pretraining versus fine-tuning seeing how the two stages differ.

### 14.3 Quick revision

Fine-tuning is worth doing when a general model has a real measured gap whose value justifies the cost of closing it. The next lesson covers pretraining versus fine-tuning seeing how the two stages differ.

