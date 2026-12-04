# When to Fine-Tune and When Not To

*AI Engineer › Fine-Tuning › Introduction to Fine-Tuning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/when-to-fine-tune-and-when-not-to

The previous lesson covered the fine-tuning workflow. This last lesson of the module answers the question that comes before that workflow: should you fine-tune at all? It pulls together the comparisons with prompting and RAG from this module into one practical checklist.

![Fine-tuning being the right choice when there is a stable high volume need simpler approaches were already tried and value clearly justifies the cost](../images/when-to-fine-tune-and-when-not-to/1785846538146-775279702.png)

*This is exactly the checklist of signals suggesting fine-tuning is genuinely the right choice for a given situation.*

---

## 1. Introduction

### 1.1 What is it?

This is the judgement of whether fine-tuning is the right tool for a specific gap. It rests on evidence: how well the best prompt scores and what kind of gap remains and how much good data you have and how often the need occurs.

### 1.2 Why does it exist?

Fine-tuning is powerful but it has real costs: data collection and review then training then evaluation then hosting a custom model then repeating all of it when the base model changes. Many problems are solved faster by a better prompt or by structured outputs or by RAG.

### 1.3 Why should you learn it?

In real teams the most valuable skill is often saying no to an unneeded fine-tune and yes to the right one with numbers to back it up. This checklist is also a common interview topic.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A good doctor in a district hospital does not send every patient for an MRI. They first take a history and try simple tests and order the costly scan only when the simple checks point to it. Fine-tuning is the MRI of model adaptation: very useful when indicated and wasteful as a first step.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A product manager asks for a fine-tuned model because the chatbot sometimes forgets to add the GST note. A quick look shows the rule is not in the system prompt at all. Adding one line fixes 98 percent of cases in an hour. Without a checklist the team might have spent three weeks building a dataset.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> This module covered why fine-tuning matters then how it compares with prompting and RAG then transfer learning and the types and the workflow. This lesson turns all of that into one decision you can apply to any new request.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Readiness signal | Evidence that fine-tuning is likely to help such as a stable gap the best prompt cannot close |
| Warning sign | Evidence that fine-tuning is the wrong tool such as facts that change every month |
| Simpler approach | Prompting or few-shot examples or structured outputs or RAG which can be tried without training |
| Measured gap | The difference between the target score and the best prompt score on a fixed evaluation set |
| Distillation | Fine-tuning a smaller model on outputs of a larger one to cut cost and latency |
| Justified cost | When the expected gain in quality or cost clearly outweighs data and training and hosting effort |

### 3.2 Fundamental principles

Avoid fine-tuning when the gap is missing or changing facts which RAG handles better. Avoid it when a better prompt or structured output feature already meets the target and when you have too few clean examples. Also avoid it when the data cannot legally be used for training.

![Avoiding fine-tuning when knowledge changes frequently prompting alone already works or data is too limited or low quality](../images/when-to-fine-tune-and-when-not-to/1785846540787-829531874.png)

*These are exactly the signals suggesting fine-tuning is premature or unnecessary and a simpler approach should be tried first.*

### 3.3 Important components

- Readiness signals: stable behaviour gap and enough clean examples and high volume and a measured plateau in prompt work.
- Warning signs: changing facts and missing evaluation set and tiny or messy data and data you are not allowed to train on.
- Good reasons beyond quality: distilling a large model into a smaller cheaper one and cutting long prompts at high volume.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Build a small evaluation set and set a target score.
> - Write the best prompt you can and use structured outputs if the problem is format. Score it.
> - If it meets the target stop. No fine-tuning needed.
> - If the failures are missing or changing facts use RAG.
> - If the failures are stable behaviour or format or style check data: enough clean examples and permission to train on them.
> - If data is ready and volume or value justifies it fine-tune and run the workflow from the previous lesson.

### 4.2 Internal processing

Each step is cheaper than the next so you rule out the cheap options first. Fine-tuning is reached only when every simpler option has been tried and measured.

![A decision point applying a readiness checklist fine-tuning if signals present a simpler approach if absent](../images/when-to-fine-tune-and-when-not-to/1785846542957-896640058.png)

*This flow is exactly the practical decision process this entire module has been building toward.*

### 4.3 Data flow

The readiness checklist has four parts: a measured gap that persists after prompt work and is about behaviour not facts plus enough clean permitted data plus enough volume or value to pay for training and hosting plus a plan to evaluate and maintain the model.

![Good quality data a measured persistent gap and clear business value together forming a readiness checklist](../images/when-to-fine-tune-and-when-not-to/1785846544898-857860078.png)

*This is exactly what a genuine readiness checklist looks like combining data evidence and value into one clear judgment.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A business request goes through the checklist. It ends in one of four outcomes: improve the prompt or use RAG or collect more data first or fine-tune possibly together with RAG.

![A business need with a readiness checklist applied leading to fine-tuning or a simpler approach](../images/when-to-fine-tune-and-when-not-to/1785846546696-620396689.png)

*This end-to-end view is exactly how this decision fits within the broader model adaptation landscape covered throughout this course closing out this introductory module.*

### 5.2 Component interaction

- The next module covers foundation models and LLM basics starting with encoder models.
- This lesson draws on why-fine-tuning and fine-tuning-vs-prompt-engineering and fine-tuning-vs-rag from this module.
- The rest of the Fine-Tuning part of this course assumes the decision to fine-tune has been made with this checklist.

### 5.3 Scalability considerations

Writing the checklist down lets a team apply it to dozens of requests the same way. It also creates a record that can be reviewed when a project disappoints.

### 5.4 Where it fits in production

Mature AI teams ask for an evaluation set and a best prompt score before approving any fine-tuning work.

---

## 6. Examples

### 6.1 Beginner example

Replies sometimes come back as broken JSON. Before fine-tuning try the structured output or JSON schema feature that most major model APIs now offer. It usually fixes format problems without any training.

### 6.2 Intermediate example

A medical coding team finds that even with a long prompt the model picks wrong billing codes for 25 percent of notes in a consistent way. They have 20,000 notes coded by experts with permission to use them and process 50,000 notes a day. That is a strong case for fine-tuning together with RAG for code descriptions that change yearly.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> An AI platform team reviews every fine-tuning request with the same form: target metric and best prompt score and type of failure and data size and data permission and daily volume. Most requests in a quarter end as prompt fixes or RAG. The few that are approved come with clear numbers and almost all of them ship.

---

## 7. Code Implementation

### 7.1 Complete implementation

The runnable example below turns the checklist into code. It returns a decision and the reasons for four realistic requests.

```python
from dataclasses import dataclass


@dataclass
class Need:
    name: str
    prompt_eval_score: float
    target_score: float
    knowledge_changes_monthly: bool
    is_behaviour_or_format: bool
    clean_examples: int
    calls_per_day: int
    data_allowed_for_training: bool


def decide(need):
    reasons = []
    if need.prompt_eval_score >= need.target_score:
        return "prompting", ["prompting already meets the target on the eval set"]
    if not need.data_allowed_for_training:
        return "do not fine-tune", ["the data cannot legally be used for training"]
    if need.knowledge_changes_monthly and not need.is_behaviour_or_format:
        return "RAG", ["the gap is missing facts that keep changing"]
    if need.clean_examples < 200:
        reasons.append(f"only {need.clean_examples} clean examples, collect more first")
        return "improve prompt and collect data", reasons
    reasons.append("the gap is behaviour or format and persists after prompt work")
    if need.calls_per_day >= 10_000:
        reasons.append("high volume makes shorter prompts and a smaller model pay off")
    if need.knowledge_changes_monthly:
        return "fine-tune + RAG", reasons + ["facts still change so keep retrieval for them"]
    return "fine-tune", reasons


if __name__ == "__main__":
    needs = [
        Need("Reply tone for support", 0.91, 0.90, False, True, 1500, 20_000, True),
        Need("Answer from price list", 0.62, 0.90, True, False, 800, 5_000, True),
        Need("Insurance claim JSON", 0.71, 0.95, False, True, 120, 30_000, True),
        Need("Clinical note coding", 0.70, 0.92, True, True, 4000, 50_000, True),
    ]
    for need in needs:
        verdict, why = decide(need)
        print(f"{need.name:<26} -> {verdict}")
        for reason in why:
            print(f"{'':<29}{reason}")
```

```text
Reply tone for support     -> prompting
                             prompting already meets the target on the eval set
Answer from price list     -> RAG
                             the gap is missing facts that keep changing
Insurance claim JSON       -> improve prompt and collect data
                             only 120 clean examples, collect more first
Clinical note coding       -> fine-tune + RAG
                             the gap is behaviour or format and persists after prompt work
                             high volume makes shorter prompts and a smaller model pay off
                             facts still change so keep retrieval for them
```

### 7.2 Code explanation

- Need holds the evidence for one request: the best prompt score and target and the type of gap and data size and volume and data permission.
- decide checks the cheapest exits first: prompting already good enough then data not permitted then a pure knowledge gap which goes to RAG.
- The 200 example threshold is this team's own rule. Providers report that even 50 to 100 good examples can show a clear improvement so set the bar from your own experiments.
- The clinical case returns fine-tune plus RAG because the behaviour gap is stable and volume is high but code descriptions still change.

### 7.3 Best coding practices

- Rule out the cheap options first and record their scores.
- Write the decision and the numbers behind it in the project document.
- Revisit the decision when the base model or prices or volume change.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Evaluation tools such as promptfoo and OpenAI Evals and Ragas to measure the best prompt and RAG before deciding.
- Tokenizers and provider price pages to estimate the cost of long prompts at your volume.
- Structured output features in provider SDKs and libraries such as Instructor or Outlines for format problems.

### 8.2 Frameworks

A one page decision template with the fields from the code example works well. Teams often keep it next to the evaluation set in the repo.

### 8.3 Tools

A cost script like the one in the fine-tuning versus prompt engineering lesson shows whether the volume justifies training and hosting a custom model.

### 8.4 When to use each

| Signal | Points to |
|---|---|
| Best prompt already meets the target | Do not fine-tune |
| Wrong or old facts | RAG |
| Broken JSON or format | Structured outputs first |
| Stable style or format gap after prompt work | Fine-tune |
| Big model works but is too slow or costly | Distil into a smaller fine-tuned model |
| Fewer than about 50 clean examples | Collect data first |
| Data not allowed for training | Do not fine-tune |

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Prevents weeks of work on fine-tunes that a prompt or RAG would have replaced.
- Gives the team a shared language and a record for each decision.
- Makes the approved fine-tuning projects far more likely to succeed.

### 9.2 Drawbacks

- Building an evaluation set and measuring a best prompt takes effort up front.
- A checklist applied blindly can reject an unusual but valuable case.
- Thresholds such as minimum data size are rules of thumb and vary by task.

### 9.3 Trade-offs

You spend a little time measuring before deciding in return for avoiding much larger wasted projects. Treat the checklist as a guide for judgement not a replacement for it.

### 9.4 Common mistakes

- Fine-tuning reflexively whenever the model makes a mistake.
- Fine-tuning to add knowledge that changes every month.
- Comparing the fine-tuned model with a weak prompt instead of the best one.
- Training on customer data without checking whether the contract allows it.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is prompt first then RAG for knowledge then fine-tuning for stable behaviour gaps with evidence at every step.

### 10.2 Optimization techniques

Time box the prompt work. One or two days of focused prompt iteration against the evaluation set usually shows whether a plateau is real.

### 10.3 Performance recommendations

Recheck old fine-tuning decisions when a new base model arrives. A newer model may follow the plain prompt well enough that the custom model can be retired.

---

## 11. Real Company Usage

### 11.1 Google

Google Cloud's Vertex AI documentation presents prompt design as the starting point and tuning as the next step when prompting cannot reach the needed quality or output format for a task.

### 11.2 OpenAI

OpenAI's fine-tuning guide recommends trying prompt engineering and prompt chaining and function calling first. It lists setting style and format and improving reliability and handling tasks that are hard to describe in a prompt as good reasons to fine-tune.

### 11.3 Meta

Meta published a blog series on adapting large language models including a post titled To fine-tune or not to fine-tune that compares fine-tuning with prompting and RAG.

### 11.4 Anthropic

Anthropic's prompt engineering documentation asks you to define success criteria and build ways to test against them before working on prompts. That evaluation first habit is exactly what this checklist needs.

### 11.5 Amazon

Amazon Bedrock offers Knowledge Bases for RAG and fine-tuning and model distillation so a team can pick the option that matches the gap it measured.

### 11.6 Microsoft

Microsoft's Azure OpenAI documentation has a page on when to use fine-tuning which suggests trying prompt engineering and RAG first and lists the costs of training and hosting a fine-tuned model.

### 11.7 Production architecture

A typical production team keeps a decision record for each fine-tuning request with the evaluation set and best prompt score and failure type and data and volume and the outcome.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Apply the checklist to three real or imagined requests from a product you know and write a one page decision for each.

### 12.2 Step-by-step implementation

1. For each request write the target metric and build 30 to 50 test cases.
2. Write the best prompt and score it and label each failure as fact or behaviour.
3. Fill in the Need fields from the code example and run decide.
4. Write down whether you agree with the result and what extra evidence would change it.

### 12.3 Production-ready approach

A production ready approach stores each decision record next to the evaluation set and links it from the model registry if a model is trained.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is approving a fine-tune for a knowledge gap. The model learns the facts that were true at training time and then answers confidently with them after they change.

### 13.2 Debugging techniques

When a fine-tuning project disappoints open its decision record. Check whether the gap was really behaviour and whether the prompt baseline was really the best one.

### 13.3 Monitoring

Track how many requests end in each outcome and how approved fine-tunes perform after launch. Use this to tune your thresholds.

### 13.4 Logging

Log the decision and the evidence for every request so the next team can learn from it.

### 13.5 Security

Check data permission and personal data before approving. Customer chats and medical notes often need consent or masking before they can be used for training.

### 13.6 Cost optimization

The cheapest fine-tune is the one you do not need. Each request closed by a prompt fix or RAG saves data work and GPU time and hosting cost.

---

## 14. Summary

### 14.1 Key takeaways

- Fine-tune for a stable measured behaviour gap with enough permitted data and enough volume or value.
- Do not fine-tune for changing facts or when the best prompt or structured outputs already work.
- Distilling a large model into a smaller one is a valid cost reason to fine-tune.

### 14.2 Important points to remember

- Always measure the best prompt on an evaluation set first.
- Write down the decision and the evidence.
- The next module covers foundation models and LLM basics starting with encoder models.

### 14.3 Quick revision

Fine-tune when a stable behaviour gap remains after your best prompt and you have enough clean permitted data and enough volume or value. Use prompts and structured outputs and RAG first when they fit. This closes the introduction to fine-tuning. The next module covers foundation models and LLM basics starting with encoder models.

