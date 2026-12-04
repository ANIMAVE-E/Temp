# Human Feedback Evaluation

*AI Engineer › Prompting & APIs › Prompt Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/human-feedback-evaluation

The previous lesson covered golden datasets the trusted foundation built in advance. This final lesson of the Prompt Evaluation module covers human feedback evaluation the complementary live signal collected directly from real users actually interacting with a deployed application.

![Real users interacting with the application feedback collected directly from those interactions resulting in a quality signal grounded in genuine user experience](../images/human-feedback-evaluation/1785909546006-886445710.png)

*This is exactly what human feedback evaluation provides: a live ongoing quality signal grounded in how real users actually experience the application.*

---

## 1. Introduction

### 1.1 What is it?

Human feedback evaluation means collecting quality signal directly from real users interacting with a deployed application rather than only from a fixed pre-built test set.

### 1.2 Why does it exist?

Human feedback evaluation exists because even a well-built golden dataset fixed in advance cannot capture every real evolving way users actually interact with an application over time.

### 1.3 Why should you learn it?

This lesson closes out the Prompt Evaluation module by connecting it to the most authentic possible quality signal: how real users actually experience an application in practice.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A restaurant reading actual customer reviews and comment cards gets a genuine ongoing sense of real satisfaction beyond whatever a pre-planned quality checklist alone could capture. Human feedback evaluation gives an AI application that same authentic ongoing signal.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's golden dataset and automated metrics all looked strong but real user thumbs-down feedback revealed a specific common frustration those tests had never anticipated. Human feedback surfaced a genuine gap the pre-built tests had missed.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Golden datasets covered in the previous lesson are fixed and built in advance. Human feedback evaluation complements that with a live ongoing signal reflecting how the application is genuinely being used right now.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Human feedback | Quality signal collected directly from real users interacting with an application |
| Explicit feedback | A user deliberately giving a rating such as thumbs up or down or a comment |
| Implicit feedback | A signal inferred from behaviour such as an escalation to a human agent a rephrased question or an abandoned chat |
| Pairwise preference | Showing two answers and asking which is better. People agree on this more easily than on a 1 to 5 score |
| Response rate | The share of interactions that receive any explicit rating. It is often only a few percent |

### 3.2 Fundamental principles

Golden dataset evaluation is trusted but fixed built in advance. Human feedback instead is a live ongoing signal from real actual users.

![Golden dataset evaluation being trusted but fixed and built in advance compared with human feedback being a live ongoing signal from real actual users](../images/human-feedback-evaluation/1785909548272-464446092.png)

*This comparison shows exactly why human feedback complements a golden dataset: it captures genuine evolving usage a fixed dataset cannot fully anticipate.*

### 3.3 Important components

- An easy feedback mechanism letting users quickly rate or flag a response.
- Continuous collection gathering feedback alongside every real interaction.
- A feedback loop feeding findings back into prompt refinement and the golden dataset itself.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Give users an easy way to rate or flag responses.
> - Collect that feedback alongside each interaction.
> - Aggregate and analyze feedback trends over time.
> - Findings feed back into prompt refinement and the golden dataset.

### 4.2 Internal processing

Feedback is noisy and biased so read it carefully. Most users never rate anything and the ones who do are often unhappy so the raw thumbs down rate overstates the problem. Compare rates between prompt versions and categories rather than reading one absolute number. Always join feedback with the prompt version model and category of the interaction so you can see where a problem lives. When you need a cleaner signal show two answers side by side and ask which is better. This pairwise style is also how preference data for RLHF is collected.

![Giving users an easy way to rate or flag responses collecting feedback alongside each interaction aggregating and analyzing trends findings feeding back into prompt refinement and the golden dataset](../images/human-feedback-evaluation/1785909550052-13601612.png)

*This flow is exactly the continuous loop behind human feedback evaluation connecting real user experience back into ongoing quality improvement.*

### 4.3 Data flow

Common channels for collecting human feedback include simple thumbs up or down ratings optional free-text feedback comments and support escalations as an implicit signal.

![Common channels for collecting human feedback including simple thumbs up or down ratings optional free-text feedback comments and support escalations as an implicit signal](../images/human-feedback-evaluation/1785909551758-116319467.png)

*Combining these channels together is exactly what produces a genuinely rich picture of how real users experience an application.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A production application serving real users collects feedback continuously alongside every interaction. Aggregated feedback reveals real-world quality trends and findings refine prompts and expand the golden dataset.

![A production application serving real users feedback collected continuously alongside every interaction aggregated feedback revealing real-world quality trends findings refining prompts and expanding the golden dataset](../images/human-feedback-evaluation/1785909553320-946419469.png)

*This end-to-end view is exactly how human feedback closes the loop connecting live user experience back into every other evaluation technique covered in this module.*

### 5.2 Component interaction

- The next module covers LLM APIs Fundamentals starting with what is an LLM API.
- This connects directly to golden datasets covered in the previous lesson since real feedback findings are exactly what expand and keep that dataset representative.
- It also connects to manual evaluation covered earlier in this module since human feedback is essentially manual evaluation performed continuously by real users rather than dedicated reviewers.

### 5.3 Scalability considerations

Human feedback scales naturally with real usage volume since every user interaction is a potential source of feedback without needing dedicated reviewer time.

### 5.4 Where it fits in production

Production applications treat human feedback as a continuous ongoing input into their evaluation program not a one-time or occasional check.

---

## 6. Examples

### 6.1 Beginner example

Add a thumbs up and thumbs down button under each answer. Store the rating with the interaction id and the prompt version. After a week you can see that billing answers get mostly thumbs up while shipping answers get mostly thumbs down.

### 6.2 Intermediate example

Track escalations to a human agent as implicit feedback. If the escalation rate for shipping questions doubles right after a prompt change that is a strong signal even if very few users clicked a rating button.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A customer support platform continuously collects thumbs up or down feedback analyzes trends weekly and discovers a specific question type consistently receiving negative feedback leading directly to a targeted prompt fix.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a feedback log that stores explicit ratings and escalations with the prompt version and category then summarises them and turns negative comments into golden dataset candidates. It runs without any API key.

```python
from collections import defaultdict

feedback_log = []


def record_feedback(interaction_id, prompt_version, category, rating=None, escalated=False, comment=None):
    feedback_log.append({
        "interaction_id": interaction_id,
        "prompt_version": prompt_version,
        "category": category,
        "rating": rating,
        "escalated": escalated,
        "comment": comment,
    })


def summarise(group_key):
    groups = defaultdict(list)
    for f in feedback_log:
        groups[f[group_key]].append(f)
    for key, rows in sorted(groups.items()):
        rated = [r for r in rows if r["rating"] is not None]
        ups = sum(r["rating"] == "up" for r in rated)
        escalations = sum(r["escalated"] for r in rows)
        up_rate = f"{ups / len(rated):.2f}" if rated else "n/a"
        print(f"{key:<10} interactions={len(rows)} rated={len(rated)} up_rate={up_rate} escalations={escalations}")


record_feedback("i1", "v1", "billing", rating="up")
record_feedback("i2", "v1", "billing")
record_feedback("i3", "v1", "shipping", rating="down", escalated=True, comment="It ignored my pincode.")
record_feedback("i4", "v2", "billing", rating="up")
record_feedback("i5", "v2", "shipping", rating="down", comment="Still asks for pincode twice.")
record_feedback("i6", "v2", "shipping", escalated=True)

print("By prompt version")
summarise("prompt_version")
print("By category")
summarise("category")

new_golden = [
    {"id": f"fb-{f['interaction_id']}", "category": f["category"], "note": f["comment"]}
    for f in feedback_log if f["rating"] == "down" and f["comment"]
]
print("Candidates for the golden dataset:", new_golden)
```

Running this prints:

```text
By prompt version
v1         interactions=3 rated=2 up_rate=0.50 escalations=1
v2         interactions=3 rated=2 up_rate=0.50 escalations=1
By category
billing    interactions=3 rated=2 up_rate=1.00 escalations=0
shipping   interactions=3 rated=2 up_rate=0.00 escalations=2
Candidates for the golden dataset: [{'id': 'fb-i3', 'category': 'shipping', 'note': 'It ignored my pincode.'}, {'id': 'fb-i5', 'category': 'shipping', 'note': 'Still asks for pincode twice.'}]
```

The version summary shows no difference between v1 and v2. The category summary shows the real problem: shipping answers. Grouping is what turns raw feedback into a finding.

### 7.2 Code explanation

- record_feedback stores each interaction with its prompt version category rating escalation flag and comment. Unrated interactions are kept too because escalations still count.
- summarise groups the log by any field and reports the up rate among rated interactions and the escalation count.
- The last step turns thumbs down comments into candidate golden dataset examples so the same complaint becomes a permanent test case after someone labels it.

### 7.3 Best coding practices

- Make feedback collection genuinely easy and low-friction since users are unlikely to provide feedback if it requires real effort.
- Feed negative feedback findings directly into the golden dataset turning real user pain points into permanent test cases.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Product analytics tools such as PostHog or Mixpanel collect feedback events alongside other usage events.
- LangSmith and Langfuse let you attach user feedback scores to the exact traced LLM call that produced an answer.
- Annotation tools such as Label Studio and Argilla are used when reviewers label or compare answers in bulk.

### 8.2 Frameworks

RLHF which you will study in the Alignment Training module of the Fine-Tuning course uses human preference comparisons to train a model and not only to evaluate it.

### 8.3 Tools

Support ticket and escalation tracking tools provide a rich source of implicit human feedback signal.

### 8.4 When to use each

Collect human feedback continuously for any production application using it to complement validate and expand golden dataset and automated evaluation efforts.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Human feedback captures genuine real-world quality issues a fixed test set could never fully anticipate.
- It scales naturally with usage requiring no dedicated reviewer time to collect.

### 9.2 Drawbacks

- Feedback response rates from real users are often low producing a potentially biased or incomplete sample.
- Implicit signals like escalation rate can be ambiguous and need careful interpretation.

### 9.3 Trade-offs

Human feedback trades some noise and potential bias for a genuinely authentic continuously updated signal of real user experience.

### 9.4 Common mistakes

- Making feedback collection too effortful resulting in very few users actually providing it.
- Not feeding negative feedback findings back into the golden dataset missing the opportunity to permanently capture the lesson learned.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice collects human feedback continuously and low-friction treating it as an essential complement to pre-built evaluation sets.

### 10.2 Optimization techniques

Combine explicit feedback like ratings with implicit signals like escalation rate for a more complete picture of real quality.

### 10.3 Performance recommendations

Regularly review negative feedback trends and feed specific recurring issues directly into the golden dataset as new permanent test cases.

---

## 11. Real Company Usage

### 11.1 Google

The Gemini app shows thumbs up and thumbs down buttons on every response so users can rate answers and add a comment.

### 11.2 OpenAI

ChatGPT shows thumbs up and down buttons on responses. OpenAI's InstructGPT work trained models from human labellers ranking several model answers to the same prompt.

### 11.3 Meta

Meta's Llama 2 paper describes collecting over one million binary human preference comparisons to train its reward models.

### 11.4 Anthropic

Anthropic released the HH-RLHF dataset of human preference comparisons between pairs of assistant answers for helpfulness and harmlessness research.

### 11.5 Amazon

Amazon Bedrock model evaluation supports human evaluation jobs where your own team or an AWS managed team rates or compares model responses.

### 11.6 LMArena

LMArena collects pairwise votes from people comparing two anonymous model answers and turns them into a public model ranking.

### 11.7 Production architecture

A typical production architecture collects human feedback continuously feeding aggregated findings back into prompt refinement and golden dataset expansion.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small feedback collection and analysis tool then use a discovered negative feedback pattern to add a new golden dataset example.

### 12.2 Step-by-step implementation

1. Implement a simple feedback recording function.
2. Simulate several feedback entries including at least one negative one with a comment.
3. Analyze the aggregated feedback for trends.
4. Convert the negative feedback finding into a new golden dataset example.

### 12.3 Production-ready approach

A production-ready approach collects feedback continuously with low friction analyzes trends regularly and feeds findings directly into golden dataset expansion and prompt refinement.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a feedback mechanism that is technically present but so effortful or hidden that almost no real users actually use it.

### 13.2 Debugging techniques

When feedback volume seems surprisingly low review the actual user experience of providing feedback checking for unnecessary friction.

### 13.3 Monitoring

Monitor feedback trends continuously treating a shift in positive or negative rate as an early signal worth investigating.

### 13.4 Logging

Log every piece of feedback with enough context to trace it back to the specific interaction and prompt version involved.

### 13.5 Security

Handle feedback comments containing potentially sensitive user information carefully following the same privacy practices as other user data.

### 13.6 Cost optimization

Human feedback scales at essentially no additional cost beyond normal usage making it one of the most cost-efficient evaluation signals available.

---

## 14. Summary

### 14.1 Key takeaways

- Human feedback evaluation collects quality signal directly from real users interacting with a deployed application.
- It captures genuine evolving usage patterns a fixed golden dataset alone cannot fully anticipate.
- Findings should feed back into both prompt refinement and golden dataset expansion.

### 14.2 Important points to remember

- Make feedback collection genuinely low-friction for real users.
- Combine explicit ratings with implicit signals like escalation rate.
- The next module covers LLM APIs Fundamentals starting with what is an LLM API.

### 14.3 Quick revision

Human feedback evaluation collects quality signal directly from real users capturing genuine evolving usage patterns and feeding findings back into prompt refinement and golden dataset expansion. This completes the Prompt Evaluation module. The next module covers LLM APIs Fundamentals starting with what is an LLM API.

