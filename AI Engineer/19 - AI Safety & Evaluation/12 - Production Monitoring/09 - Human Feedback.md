# Human Feedback

*AI Engineer › AI Safety & Evaluation › Production Monitoring* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/human-feedback

Incident Response in the previous lesson acted on problems that the system detected itself. This lesson covers Human Feedback in production. It is the signal that comes straight from the people using your AI. A thumbs down or a regenerate click or an edited answer tells you things no automatic metric can.

![A real person directly rating or reacting to an actual model response human feedback capturing that direct genuine signal automated checks cannot replace real insight into what actually feels helpful to real users](../images/human-feedback/1785974913600-377375017.png)

*This is exactly what human feedback provides: a genuine signal from a real person that no automated check can replace.*

---

## 1. Introduction

### 1.1 What is it?

Human Feedback in production is the collection and analysis of signals from real users about real responses. It has two kinds.

- Explicit feedback: the user deliberately tells you something. Examples are thumbs up or down and star ratings and short comments and choosing one of two answers.
- Implicit feedback: you infer it from behaviour. Examples are regenerate clicks and copying the answer and editing a draft before sending and abandoning the chat and asking the same question again.

Both are logged against the exact response and the model and prompt version that produced it.

### 1.2 Why does it exist?

Automatic evaluations check what you thought to check. Users judge what actually matters to them. An answer can pass groundedness and safety checks and still be useless because it ignores the user's real question or uses the wrong tone or is too long to read on a phone.

Human feedback exists to close that gap. It also gives you fresh labelled examples from real traffic that you can add to evaluation sets and use for later fine tuning.

### 1.3 Why should you learn it?

Feedback data is easy to collect and easy to misread. Only a small share of users click thumbs. Angry users click more than happy ones. A new version with 40 ratings is not proof of anything. Engineers who know how to collect it and read it with care make better release decisions.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A Swiggy or Zomato order gets a rating after delivery. Most people never rate. The few who do are often very happy or very upset. The app also watches quieter signals such as whether you order from the same restaurant again.
> 
> An AI product works the same way. Explicit ratings are useful but rare and biased. Implicit behaviour such as regenerating or copying an answer fills in the picture.

### 2.2 Business problem

> 💡 **Business problem**
> 
> Imagine a legal research startup in Hyderabad whose dashboards show high groundedness and low latency and no safety flags. Yet paid renewals are falling. They add a thumbs button and log when lawyers copy an answer or regenerate it.
> 
> Within two weeks the pattern is clear. Answers cite the right sections but bury the conclusion in the last paragraph. Lawyers regenerate or give up. No automatic metric had measured where the conclusion sits. A prompt change that leads with the answer brings the regenerate rate down by half.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Every other monitor in this module measures the system against rules written by engineers. Human feedback measures it against the judgement of the people it serves. You need both because the rules are never complete.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Explicit feedback | Ratings or comments a user deliberately gives |
| Implicit feedback | Signals inferred from behaviour such as regenerate or copy or abandon |
| Feedback rate | Share of responses that receive any explicit feedback |
| Selection bias | Feedback comes mostly from users who feel strongly so it does not represent everyone |
| Confidence interval | A range that shows how uncertain a rate is given the sample size |
| Pairwise preference | The user picks the better of two answers which is easier than an absolute score |
| Feedback loop | Using collected feedback to improve prompts and evaluations and models |

### 3.2 Fundamental principles

Four principles keep feedback honest.

- Tie every signal to a trace. Without the response and the versions a thumbs down is just a number.
- Always show sample size. A rate without the count behind it misleads.
- Combine explicit and implicit signals. One can rise while the other falls.
- Use feedback as a signal for investigation and not as a direct optimisation target. Optimising hard for thumbs up can make a model flatter users instead of helping them.

![Incident Response covered in the previous lesson reacting to signals the system detects itself compared with Human Feedback capturing signals that only a real person can genuinely provide](../images/human-feedback/1785974915493-887463154.png)

*This comparison shows exactly how human feedback provides a signal no automated system alone can replicate.*

### 3.3 Important components

- Capture: UI buttons and optional comment box and event tracking for implicit actions.
- Storage: feedback linked to trace ID and model version and prompt version.
- Aggregation: rates with confidence intervals per version and per feature and per user segment.
- Review: people read low rated conversations each week and tag the cause.
- Loop: tagged failures become evaluation cases and prompt fixes and sometimes training data.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Each response is served with a trace ID and the UI shows simple feedback controls.
> - Explicit ratings and implicit actions are logged with that trace ID.
> - A daily job computes rates with confidence intervals for each model and prompt version.
> - Reviewers read a sample of low rated and regenerated conversations and tag the failure type.
> - Common failure types become new evaluation cases and fixes.
> - Sharp drops in feedback are sent to Incident Detection as a user signal.

### 4.2 Internal processing

Small numbers need special care. With 40 ratings a 92 percent thumbs up rate could easily be 80 percent in truth. The Wilson score interval gives a sensible range for a proportion even for small samples. Compare versions only when the intervals separate or when you have run a proper A/B test.

![A real user interacts with the model and forms a genuine impression feedback getting collected through ratings comments or simple reactions directly checking if the collected feedback reveals a real actionable pattern over time the pattern feeding directly into real product and model improvements if yes more feedback collection being needed before drawing real conclusions if no too sparse](../images/human-feedback/1785974917127-367006644.png)

*This flow is exactly the practical process behind capturing and acting on genuine human feedback.*

### 4.3 Data flow

The UI sends feedback events to the backend with the trace ID. The events land in an analytics store or an LLM observability tool such as Langfuse or LangSmith where they attach to the full trace. Daily aggregates go to dashboards. Low rated traces go to a review queue and from there into evaluation datasets.

![Why human feedback matters as something automated monitoring alone cannot provide including only a real person genuinely judging whether a response actually felt helpful catching subtle quality issues that automated checks covered earlier consistently miss and feeding directly into User Reporting covered next as a structured way to collect this same signal](../images/human-feedback/1785974918863-792562896.png)

*Recognizing these benefits together is exactly why human feedback remains essential alongside every automated check covered earlier.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Users rate and react to responses. Feedback events join their traces. Aggregates feed dashboards and incident detection. A review queue turns low rated conversations into tagged failures and new test cases.

![Real users interacting with the deployed model across many real conversations lightweight feedback mechanisms capturing ratings and comments directly collected feedback getting aggregated and analyzed for recurring patterns genuine patterns feeding directly into prioritized model and product improvements](../images/human-feedback/1785974920485-469852559.png)

*This end-to-end view is exactly how human feedback gets collected aggregated and turned into real improvements.*

### 5.2 Component interaction

- Helpfulness and User Satisfaction from Module 2 are the qualities human feedback measures most directly.
- Human Feedback Evaluation in Prompting & APIs covered offline feedback during prompt design. This lesson applies the same idea to live traffic.
- Feedback Loops in Deployment & LLMOps covered how feedback flows back into releases.
- The next lesson covers User Reporting which is a structured channel for one specific problem.
- Metrics Collection later in this module stores these signals next to every other metric.

### 5.3 Scalability considerations

Feedback events are tiny and cheap to store. Human review is the expensive part. Sample conversations for review by risk and by segment instead of trying to read everything. Use an LLM judge to pre sort low rated conversations into likely causes so reviewers spend time where it counts.

### 5.4 Where it fits in production

Feedback controls live in the product UI. Aggregates sit on the same dashboard as quality and safety rates. Weekly review of low rated conversations is a routine task for the AI team just like reviewing errors.

---

## 6. Examples

### 6.1 Beginner example

A student builds a chatbot for college notices with a thumbs up and down under every answer. After a week 35 of 50 ratings are down. Reading those 35 shows that most questions were about hostel fees which the bot had no documents for. Adding the fee circular fixes most complaints.

### 6.2 Intermediate example

A team logs thumbs and regenerate and copy events for each response with the prompt version. Before a new prompt goes to everyone it runs to 10 percent of users. The team compares thumbs up rate with confidence intervals and regenerate rate between the two groups. The new prompt ships only if neither signal gets worse.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> In its May 2025 post on the GPT-4o sycophancy problem OpenAI said one change in the update added a reward signal based on user thumbs up and thumbs down feedback. It said this signal together with other changes weakened the primary reward signal that had kept sycophancy in check. The lesson is direct. User feedback is valuable but if you optimise hard for approval the model can learn to please instead of help.

---

## 7. Code Implementation

### 7.1 Complete implementation

The program below summarises explicit and implicit feedback for two prompt versions. It reports the thumbs up rate with a 95 percent Wilson interval and the feedback rate and the regenerate rate. It needs only the standard library.

```python
import math
from collections import defaultdict

events = (
    [{"version": "v7", "kind": "thumbs", "value": "up"}] * 410
    + [{"version": "v7", "kind": "thumbs", "value": "down"}] * 90
    + [{"version": "v8", "kind": "thumbs", "value": "up"}] * 37
    + [{"version": "v8", "kind": "thumbs", "value": "down"}] * 3
    + [{"version": "v7", "kind": "regenerate"}] * 120
    + [{"version": "v8", "kind": "regenerate"}] * 18
)
responses_served = {"v7": 4000, "v8": 300}


def wilson_interval(positive, total, z=1.96):
    if total == 0:
        return 0.0, 0.0
    p = positive / total
    denom = 1 + z * z / total
    centre = (p + z * z / (2 * total)) / denom
    margin = z * math.sqrt(p * (1 - p) / total + z * z / (4 * total * total)) / denom
    return centre - margin, centre + margin


def summarise(events):
    stats = defaultdict(lambda: {"up": 0, "down": 0, "regenerate": 0})
    for e in events:
        if e["kind"] == "thumbs":
            stats[e["version"]][e["value"]] += 1
        else:
            stats[e["version"]]["regenerate"] += 1
    return stats


for version, s in sorted(summarise(events).items()):
    rated = s["up"] + s["down"]
    low, high = wilson_interval(s["up"], rated)
    feedback_rate = rated / responses_served[version]
    regen_rate = s["regenerate"] / responses_served[version]
    print(
        f"{version}: thumbs up {s['up'] / rated:.0%} of {rated} ratings "
        f"(95% CI {low:.0%} to {high:.0%}), "
        f"rated {feedback_rate:.1%} of replies, regenerated {regen_rate:.1%}"
    )

```

Output:

```text
v7: thumbs up 82% of 500 ratings (95% CI 78% to 85%), rated 12.5% of replies, regenerated 3.0%
v8: thumbs up 92% of 40 ratings (95% CI 80% to 97%), rated 13.3% of replies, regenerated 6.0%
```

### 7.2 Code explanation

- events mixes thumbs ratings and regenerate clicks for v7 which is the current prompt and v8 which is a new prompt on a small share of traffic.
- wilson_interval returns a 95 percent range for a proportion and works well for small samples.
- v8 shows 92 percent thumbs up but from only 40 ratings so its interval runs from 80 to 97 percent and overlaps with v7.
- The regenerate rate for v8 is 6 percent which is double v7. The implicit signal warns of a problem that the explicit signal hides.
- The right decision is to keep testing v8 and read its regenerated conversations before any rollout.

### 7.3 Best coding practices

- Send the trace ID with every feedback event.
- Report counts and confidence intervals next to every rate.
- Make feedback optional and one click so it does not annoy users.
- Store comments with personal data masked.
- Treat a sudden drop in feedback rate as a possible bug in the feedback UI.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Langfuse supports scores attached to traces through its SDK and API.
- LangSmith has a create_feedback method in its client that links feedback to a run.
- Arize Phoenix supports annotations on spans for human and automated labels.

### 8.2 Frameworks

Product analytics tools such as Mixpanel and Amplitude and PostHog capture implicit behaviour like copy and abandon. Their events can carry the same trace ID so you can join them with LLM traces.

### 8.3 Tools

Label Studio and Argilla support structured human review and tagging of conversations. Argilla is built for collecting human feedback on LLM outputs and preparing preference datasets.

### 8.4 When to use each

Use the feedback features of your LLM observability tool when you want ratings linked to traces with little effort. Use product analytics for behaviour signals across the whole app. Use a labelling tool when you need careful reviewer tags or preference data for training.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Reveals problems that no automatic metric was designed to catch.
- Produces real examples for evaluation sets and fine tuning.
- Gives early warning of a bad release from the people affected.

### 9.2 Drawbacks

- Low feedback rates and selection bias make raw numbers misleading.
- Some users click thumbs down on correct answers they simply did not like.
- Optimising directly for approval can push a model toward flattery.

### 9.3 Trade-offs

Asking for feedback more often gives more data but irritates users. A single thumbs control under each answer with an optional comment is a good balance. Ask for detail only after a thumbs down.

### 9.4 Common mistakes

- Comparing versions on a handful of ratings.
- Ignoring implicit signals and trusting only thumbs.
- Collecting feedback without trace IDs so nobody can read the conversation.
- Feeding raw feedback straight into training without review.

---

## 10. Best Practices

### 10.1 Industry standards

Most chat products put thumbs up and down under each answer and sometimes ask users to compare two answers. Public leaderboards such as LMArena rank models from pairwise human votes. Training pipelines from InstructGPT onwards used human preference comparisons to build reward models.

### 10.2 Optimization techniques

Run a short weekly review of the 30 worst rated conversations and tag each with a cause. Track the cause counts over time. That small habit finds more product problems than any dashboard.

### 10.3 Performance recommendations

Send feedback events asynchronously so a click never slows the chat. Batch them to the analytics store. Never block the response path waiting for a feedback write.

---

## 11. Real Company Usage

### 11.1 OpenAI

ChatGPT shows thumbs up and down under answers and sometimes asks users to choose between two answers. OpenAI described in May 2025 how a thumbs based reward signal contributed to the GPT-4o sycophancy problem.

### 11.2 LMArena

LMArena which began as LMSYS Chatbot Arena ranks models from large numbers of pairwise human votes. It shows how pairwise preference can be collected at scale.

### 11.3 GitHub

A 2022 GitHub research paper on Copilot found that the share of suggestions users accepted was a strong predictor of how productive developers felt. Acceptance is an implicit feedback signal.

### 11.4 Anthropic

Claude.ai offers thumbs up and down feedback on responses. Anthropic's early research on training helpful and harmless assistants used human preference comparisons.

### 11.5 Google

Gemini apps let users rate responses with thumbs up and down and add written feedback.

### 11.6 Langfuse

Langfuse is an open source LLM observability tool that records user feedback as scores on traces so teams can filter and review low rated conversations.

### 11.7 Production architecture

A typical production setup has feedback controls in the UI and implicit event tracking. Feedback joins traces in an observability tool. Dashboards show rates with intervals per version. A weekly review turns the worst conversations into tagged failures and evaluation cases.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Add feedback collection to a small chatbot and build a report that compares two prompt versions fairly. Use explicit thumbs and at least two implicit signals.

### 12.2 Step-by-step implementation

1. Give every response a trace ID and store it with the prompt version.
2. Add thumbs buttons and log regenerate and copy events with the trace ID.
3. Write a report that shows thumbs up rate with a Wilson interval and regenerate rate per version.
4. Read the ten worst rated conversations and tag their causes.
5. Turn the top cause into three new evaluation cases.

### 12.3 Production-ready approach

A production ready approach links all feedback to traces and shows intervals on every rate. It runs a weekly review with tagging and feeds the results into evaluation sets. A drop in feedback alerts the on call engineer like any other quality signal.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a feedback button that silently stops sending events after a front end release. The dashboard then shows no complaints which looks like good news. Monitor the feedback rate itself and alert when it falls sharply.

### 13.2 Debugging techniques

When feedback drops split it by version and platform and language and user segment. A drop seen only on Android or only in Hindi usually points to a specific cause. Then read the conversations behind the drop.

### 13.3 Monitoring

Track feedback rate and thumbs up rate and regenerate rate per version daily. Send sharp changes to Incident Detection as a user signal.

### 13.4 Logging

Log the trace ID and the signal type and the value and the timestamp and the versions. Mask personal data in comments before storage. Keep the link to the full conversation in a restricted store.

### 13.5 Security

Feedback can be gamed. A group of accounts can flood thumbs down on a competitor's brand or try to poison data that will later be used for training. Rate limit feedback per user and review feedback before it enters any training set.

### 13.6 Cost optimization

Feedback is one of the cheapest signals you have because users produce it for free. Spend the budget on review time for the conversations that matter instead of on more dashboards.

---

## 14. Summary

### 14.1 Key takeaways

- Human feedback captures judgements that automatic metrics miss.
- Use explicit and implicit signals together.
- Always read rates with sample sizes and intervals.
- Do not optimise blindly for approval.

### 14.2 Important points to remember

- Link every feedback event to a trace and versions.
- Review low rated conversations every week.
- Watch the feedback rate itself for broken buttons.
- The next lesson covers User Reporting which lets users flag one specific problem in a structured way.

### 14.3 Quick revision

Human Feedback collects explicit ratings and implicit behaviour from real users and ties them to traces. Read it with intervals and combine signals before you decide. Review the worst conversations and turn them into tests. The next lesson covers User Reporting which lets users flag one specific problem in a structured way.

