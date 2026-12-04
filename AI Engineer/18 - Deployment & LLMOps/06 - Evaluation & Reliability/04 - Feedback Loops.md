# Feedback Loops

*AI Engineer › Deployment & LLMOps › Evaluation & Reliability* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deployment-llmops/feedback-loops

Drift Detection in the previous lesson tells you that live inputs or outputs have moved away from what the model was built for. This lesson covers Feedback Loops: the system that captures how real users react to each model or LLM response and turns those reactions into evaluation data and training data for the next version.

![A real user reacting to a model's prediction a feedback loop capturing that reaction and feeding it back into the system the model improving over time guided by real user signal](../images/feedback-loops/1785948201836-498887078.png)

*This is exactly what a feedback loop provides: a way for real user reactions to directly guide how a model improves over time.*

---

## 1. Introduction

### 1.1 What is it?

A feedback loop is a closed cycle with four parts. The application logs every response with an ID. Users react to it through explicit signals such as a thumbs up or a correction and implicit signals such as copying the answer or pressing regenerate. Those reactions are joined back to the logged response. The joined data is then used to evaluate the current version and to improve the next one through better prompts new retrieval content or fine-tuning.

### 1.2 Why does it exist?

Offline test sets are written before launch and they never fully match what real users ask. A model or prompt that is never updated stays frozen at what its builders imagined. Feedback loops exist because real users are the only source that tells you where the system actually fails today and which fixes actually helped.

### 1.3 Why should you learn it?

Almost every production LLM product has a thumbs up and thumbs down button and a regenerate button. Knowing how to log these signals properly and turn them into regression tests and preference data is a core LLMOps skill. It builds on Drift Detection from the previous lesson and on Fine-Tuning from the Hugging Face Ecosystem category since curated feedback often becomes the next fine-tuning dataset.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A restaurant that listens to customer feedback and adjusts its menu improves over time while one that never listens stays exactly the same. A feedback loop gives a model that same ability to improve based on how real users actually respond to it.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An Indian e-commerce support bot answered refund questions with an old 7 day policy after the company moved to 10 days. Agents quietly edited the bot's drafts before sending them but nobody stored those edits. The same wrong answer kept going out for weeks. Once the team logged every agent edit against the original response ID they saw the cluster of refund corrections in one day and fixed the retrieval source.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Drift Detection notices that something has changed. It does not tell you which answers were wrong or what the right answer was. Feedback loops supply exactly that: labelled examples from real traffic that show where the system fails and what users expected instead.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Explicit feedback | A signal the user gives on purpose such as a thumbs up or down a star rating or a written correction |
| Implicit feedback | A signal inferred from behaviour such as copying the answer pressing regenerate editing a draft or abandoning the chat |
| Response ID | A unique ID logged with every model response so later feedback can be joined back to the exact prompt model version and context |
| Preference pair | A prompt with a chosen answer and a rejected answer used for preference tuning methods such as DPO |
| Regression case | A real failure turned into a test case so future versions are checked against it |
| Selection bias | Feedback comes only from users who chose to react and only on items they were shown so it does not represent all traffic |
| Degenerate loop | A loop that reinforces its own past outputs such as a recommender that only learns from items it already promoted |

### 3.2 Fundamental principles

A feedback signal is only useful if it can be traced to the exact response it judges. Log the prompt version the model version the retrieved documents and the output under one response ID before any feedback arrives.

Explicit feedback is clear but rare. Public reports from chat products suggest only a small share of users ever press a rating button. Implicit feedback is plentiful but noisy: a copied answer is probably good but a user may also copy a wrong answer to complain about it. Use both and treat each as evidence rather than truth.

![A static model never updated after deployment being frozen at whatever it knew at launch time compared with a model with a feedback loop continuously learning from real user reactions over time](../images/feedback-loops/1785948203936-87956553.png)

*This comparison shows exactly why a feedback loop matters for a model expected to stay relevant and useful over the long term.*

Feedback is also biased by what the system showed. Users can only click on recommendations they saw and can only rate answers they received. A loop that retrains only on its own exposures can narrow itself over time so good loops reserve some traffic for exploration and keep a fixed human labelled test set that does not come from the loop.

### 3.3 Important components

- Instrumentation that logs every response with an ID and its full context.
- Capture points for explicit feedback such as rating buttons and correction boxes and for implicit feedback such as copy regenerate and edit events.
- A feedback store that joins events to responses and scrubs personal data such as emails and phone numbers.
- A curation step where humans or rules filter noise and resolve conflicting signals.
- Outputs of the loop: dashboards per version regression test cases and training data such as preference pairs.
- A validation gate such as an offline evaluation and an A/B test before the improved version reaches all users.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The app serves a response and logs it with a response ID model version prompt version and context.
> - The user reacts with an explicit rating or correction or with an implicit action such as copy or regenerate.
> - The reaction is stored against the same response ID with personal data scrubbed.
> - Feedback is aggregated per version so quality can be compared over time.
> - Failures are curated into regression cases and corrections into training or preference data.
> - A fixed prompt retrieval change or retrained model is evaluated offline and in an A/B test before full rollout.

### 4.2 Internal processing

Internally the hard part is the join. Feedback often arrives seconds or days after the response and sometimes from a different service such as a support agent tool. If the response ID is not passed through every layer the feedback cannot be matched to the prompt and model version that produced the answer. Teams therefore generate the ID at the API gateway and return it to the client with the response.

![A model serving a prediction to a real user the user's reaction like a click correction or rating captured that feedback stored and used to improve future training data the next model version reflecting real user behavior more closely](../images/feedback-loops/1785948205594-28048328.png)

*This flow is exactly the practical process behind turning real user reactions into a genuinely improved future model.*

### 4.3 Data flow

Data flows from the client to an event log then into a feedback table joined with the response log. From there it fans out three ways: per version quality metrics for dashboards and alerts a curated set of failures for the regression test suite and cleaned corrections or preference pairs for the next prompt or fine-tuning round. Because it reflects real behaviour this data keeps the system aligned with how usage changes over time.

![Why feedback loops matter for long-term model improvement including using real user behavior not just original training data to guide improvement helping a model adapt as real-world usage patterns change over time and turning everyday usage into a continuous source of valuable training signal](../images/feedback-loops/1785948207333-435355365.png)

*Recognizing these benefits together is exactly why a feedback loop is such a powerful tool for keeping a model relevant over time.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Many real users interacting with a deployed model's predictions generate reactions captured continuously as feedback signals. That feedback is stored and curated into improved training data letting a retrained model version reflect that accumulated real-world feedback.

![Many real users interacting with a deployed model's predictions user reactions captured continuously as feedback signals feedback stored and curated into improved training data a retrained model version reflecting that accumulated real-world feedback](../images/feedback-loops/1785948208949-663850755.png)

*This end-to-end view is exactly how a feedback loop turns everyday user interaction into a genuinely improved future model.*

### 5.2 Component interaction

- The next lesson covers Rollbacks safely reverting to a previous model version when something goes wrong.
- This connects directly to Drift Detection covered in the previous lesson and Continuous Evaluation covered earlier in this module.
- It also relates to Fine-Tuning covered earlier in Hugging Face Ecosystem that is often how accumulated feedback actually improves a model.

### 5.3 Scalability considerations

At scale write feedback events to a queue or event stream rather than the request path so a slow store never delays a response. Store raw events cheaply and aggregate them in batch. Explicit feedback is small so keep all of it while implicit events can be sampled at very high traffic.

### 5.4 Where it fits in production

The capture part runs on every request. The curation and improvement part runs on a schedule such as a weekly review of downvoted answers. The validation part plugs into Continuous Evaluation and A/B Testing from earlier in this module and Rollbacks from the next lesson protects you if a feedback driven change makes things worse.

---

## 6. Examples

### 6.1 Beginner example

The simplest loop stores a thumbs up or down per response and compares the thumbs up rate across prompt versions.

```python
import sqlite3

db = sqlite3.connect(":memory:")
db.execute("CREATE TABLE feedback (response_id TEXT, prompt_version TEXT, rating INTEGER)")

events = [
    ("r1", "v1", 1), ("r2", "v1", -1), ("r3", "v1", -1), ("r4", "v1", 1),
    ("r5", "v2", 1), ("r6", "v2", 1), ("r7", "v2", -1), ("r8", "v2", 1),
]
db.executemany("INSERT INTO feedback VALUES (?, ?, ?)", events)

rows = db.execute(
    "SELECT prompt_version, COUNT(*), AVG(rating = 1) FROM feedback GROUP BY prompt_version"
).fetchall()
for version, total, up_rate in rows:
    print(f"{version}: {total} ratings, thumbs up rate {up_rate:.0%}")

```

Output:

```text
v1: 4 ratings, thumbs up rate 50%
v2: 4 ratings, thumbs up rate 75%
```

With only four ratings per version this difference is not statistically meaningful. In practice you need hundreds of ratings per version before trusting such a gap.

### 6.2 Intermediate example

Most users never press a rating button so implicit actions carry most of the signal. This example turns copy regenerate and edit events into rough labels. A small edit means the answer was nearly right while a large edit means it was corrected.

```python
from difflib import SequenceMatcher

def implicit_label(event):
    if event["regenerated"]:
        return "bad"
    if event["edited_text"] is not None:
        similarity = SequenceMatcher(None, event["model_text"], event["edited_text"]).ratio()
        return "good" if similarity > 0.9 else "corrected"
    if event["copied"]:
        return "good"
    return "unknown"

events = [
    {"id": "a", "model_text": "Refund issued in 5 days", "edited_text": None, "copied": True, "regenerated": False},
    {"id": "b", "model_text": "Refund issued in 5 days", "edited_text": "Refund issued in 7 working days", "copied": False, "regenerated": False},
    {"id": "c", "model_text": "Please contact support", "edited_text": None, "copied": False, "regenerated": True},
    {"id": "d", "model_text": "Your order has shipped", "edited_text": None, "copied": False, "regenerated": False},
]
for e in events:
    print(e["id"], implicit_label(e))

```

Output:

```text
a good
b corrected
c bad
d unknown
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> In a support copilot every draft reply is logged with a response ID. When an agent edits a draft heavily before sending it the edited text is saved as a correction. Each week the team reviews the corrected cases and adds them to the regression suite and keeps the cleanest ones as chosen versus rejected pairs for a later fine-tuning or DPO round.

---

## 7. Code Implementation

### 7.1 Complete implementation

This implementation records feedback with personal data scrubbed and then produces the three outputs of a loop: per version thumbs up rate deduplicated preference pairs and regression test cases.

```python
import json
import re
from collections import Counter
from dataclasses import dataclass, field

EMAIL = re.compile(r"[\w.+-]+@[\w-]+\.[\w.]+")
PHONE = re.compile(r"\b\d{10}\b")

def scrub(text):
    return PHONE.sub("<PHONE>", EMAIL.sub("<EMAIL>", text))

@dataclass
class FeedbackLoop:
    events: list = field(default_factory=list)

    def record(self, response_id, model_version, prompt, answer, rating=None, correction=None):
        self.events.append({
            "response_id": response_id,
            "model_version": model_version,
            "prompt": scrub(prompt),
            "answer": scrub(answer),
            "rating": rating,
            "correction": scrub(correction) if correction else None,
        })

    def thumbs_up_rate(self):
        per_version = {}
        for e in self.events:
            if e["rating"] is None:
                continue
            ups, total = per_version.get(e["model_version"], (0, 0))
            per_version[e["model_version"]] = (ups + (e["rating"] == 1), total + 1)
        return {v: round(ups / total, 2) for v, (ups, total) in per_version.items()}

    def preference_pairs(self):
        seen = set()
        pairs = []
        for e in self.events:
            if e["rating"] == -1 and e["correction"] and e["prompt"] not in seen:
                seen.add(e["prompt"])
                pairs.append({"prompt": e["prompt"], "chosen": e["correction"], "rejected": e["answer"]})
        return pairs

    def regression_cases(self):
        cases = {e["prompt"]: e["correction"] for e in self.events if e["correction"]}
        return [{"input": p, "expected": c} for p, c in cases.items()]

loop = FeedbackLoop()
loop.record("r1", "v1", "What is the refund window?", "7 days", rating=1)
loop.record("r2", "v1", "Can I cancel after shipping? Mail me at ravi@example.com",
            "No cancellations are possible", rating=-1,
            correction="Yes. You can refuse delivery and the refund starts once the parcel returns.")
loop.record("r3", "v1", "Can I cancel after shipping? Mail me at ravi@example.com",
            "No cancellations are possible", rating=-1,
            correction="Yes. You can refuse delivery and the refund starts once the parcel returns.")
loop.record("r4", "v2", "Is COD available in Pune?", "Yes COD is available in Pune", rating=1)
loop.record("r5", "v2", "Call me on 9876543210 about my order", "Sure we will call you", rating=None)

print("Thumbs up rate:", loop.thumbs_up_rate())
print("Rating sources:", Counter(e["rating"] for e in loop.events))
pairs = loop.preference_pairs()
print("Preference pairs:", len(pairs))
print(json.dumps(pairs[0], indent=2))
print("Regression cases:", len(loop.regression_cases()))
print("Scrubbed prompt:", loop.events[4]["prompt"])

```

Output:

```text
Thumbs up rate: {'v1': 0.33, 'v2': 1.0}
Rating sources: Counter({1: 2, -1: 2, None: 1})
Preference pairs: 1
{
  "prompt": "Can I cancel after shipping? Mail me at <EMAIL>",
  "chosen": "Yes. You can refuse delivery and the refund starts once the parcel returns.",
  "rejected": "No cancellations are possible"
}
Regression cases: 1
Scrubbed prompt: Call me on <PHONE> about my order
```

### 7.2 Code explanation

- scrub replaces emails and 10 digit phone numbers before anything is stored so feedback data does not become a privacy risk.
- record keeps the model version with each event so quality can be compared across versions.
- thumbs_up_rate ignores events with no rating instead of counting them as negative.
- preference_pairs builds prompt chosen rejected records only when a user downvoted and supplied a correction and skips duplicate prompts. This is the format preference tuning libraries such as TRL expect.
- regression_cases turns every correction into a deduplicated test case for future evaluation runs.

### 7.3 Best coding practices

- Generate the response ID server side and return it to the client so every feedback event can be joined.
- Store feedback asynchronously so it never slows down the response path.
- Scrub personal data at write time not later.
- Deduplicate repeated feedback so one angry user cannot dominate the training set.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LLM observability tools such as Langfuse LangSmith and Arize Phoenix log traces and let you attach user scores to a trace ID.
- Hugging Face Datasets stores curated feedback as versioned training or evaluation data.
- Hugging Face TRL trains on preference pairs with methods such as DPO.
- Product analytics tools capture implicit events such as clicks copies and regenerations.

### 8.2 Frameworks

A/B Testing from earlier in this module is used to confirm that a feedback driven change actually improved real user metrics before it is rolled out fully.

### 8.3 Tools

Annotation tools such as Label Studio or Argilla help reviewers clean raw feedback and resolve conflicting labels before it becomes training data.

### 8.4 When to use each

Use implicit feedback for high-volume low-cost signal and explicit feedback when direct higher-quality signal matters more.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Uses real user behaviour not just pre-launch test data to find failures.
- Helps the system adapt as usage patterns change over time.
- Turns real failures into regression tests that stop the same bug from coming back.

### 9.2 Drawbacks

- Feedback is biased toward what users were shown and toward users who bother to react.
- Raw feedback is noisy and sometimes malicious so it can poison training data if used without curation.
- Stored feedback can contain personal data and needs privacy controls.

### 9.3 Trade-offs

A feedback loop trades some added complexity and careful curation effort for a model that genuinely improves from real usage over time.

### 9.4 Common mistakes

- Logging feedback without a response ID so it cannot be matched to the model version that produced it.
- Using raw uncurated feedback directly for retraining.
- Treating missing ratings as negative ratings.
- Retraining only on the loop's own exposures and never checking against an independent test set.

---

## 10. Best Practices

### 10.1 Industry standards

Production LLM products usually log traces with IDs and attach user feedback to them and review downvoted answers on a regular cadence. Launch is treated as the start of the loop and not the final step.

### 10.2 Optimization techniques

Combine implicit and explicit feedback for a richer more reliable signal than either alone.

### 10.3 Performance recommendations

Curate and review feedback before using it for retraining avoiding a noisy or biased signal degrading the next model version.

---

## 11. Real Company Usage

### 11.1 Chat assistants

ChatGPT Claude and Gemini all show thumbs up and thumbs down controls under answers. OpenAI and Anthropic have both described using human preference data to train their models through RLHF style methods.

### 11.2 Recommendation systems

Netflix YouTube and Spotify have published research on training recommenders from implicit signals such as plays watch time and skips. The same research also discusses exposure bias which is the degenerate loop risk covered above.

### 11.3 Developer tools

Code assistants such as GitHub Copilot track whether suggestions are accepted or kept in the code. Acceptance rate is a widely reported implicit quality metric for these tools.

### 11.4 Production architecture

A typical production architecture captures user feedback continuously curates it regularly and feeds it into a periodic retraining cycle closing the loop from usage back to improvement.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a feedback loop for a small FAQ chatbot that answers questions about a college admission process.

### 12.2 Step-by-step implementation

1. Return a response ID with every answer and log the question answer and prompt version against it.
2. Add thumbs up and thumbs down buttons and a correction box and track copy and regenerate events.
3. Store feedback with emails and phone numbers scrubbed.
4. Write a weekly report of thumbs up rate per prompt version and the ten most downvoted questions.
5. Turn each corrected answer into a regression test case and rerun the test set after every prompt change.
6. Validate a new prompt version with an A/B test before switching all traffic to it.

### 12.3 Production-ready approach

A production-ready approach captures feedback systematically curates it carefully and validates any retrained model against real metrics before a full rollout.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are feedback events that silently fail to send from the client and feedback that is joined to the wrong response because the ID was regenerated on retry. Both leave gaps or wrong labels in the data a future change relies on.

### 13.2 Debugging techniques

When feedback volume drops suddenly check the client event logs and compare the count of responses served with the count of feedback events received per day. When labels look wrong sample a few events and confirm that the stored answer matches what the user actually saw.

### 13.3 Monitoring

Monitor feedback volume and quality over time treating a sudden drop as seriously as any other operational metric.

### 13.4 Logging

Log every captured feedback event supporting later auditing of exactly what data informed a retrained model.

### 13.5 Security

Treat feedback as untrusted input. Users can submit abusive or deliberately wrong corrections to poison future training data so filter and review it. Scrub personal data and follow data protection rules such as India's DPDP Act when storing user text.

### 13.6 Cost optimization

Sample feedback collection at very high traffic volume if needed balancing signal quality against storage and processing cost.

---

## 14. Summary

### 14.1 Key takeaways

- A feedback loop joins user reactions to logged responses and turns them into metrics tests and training data.
- Explicit feedback is clear but rare while implicit feedback is plentiful but noisy so use both.
- Curation privacy and bias checks keep feedback driven changes reliable.

### 14.2 Important points to remember

- Capture both implicit and explicit feedback where realistic.
- Curate feedback carefully before using it for retraining.
- The next lesson covers Rollbacks safely reverting to a previous model version when something goes wrong.

### 14.3 Quick revision

A Feedback Loop captures real user reactions to a model's predictions and feeds that signal back to guide future improvement keeping a model relevant as real-world usage evolves. The next lesson covers Rollbacks safely reverting to a previous model version when something goes wrong.

