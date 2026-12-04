# Online Evaluation

*AI Engineer › AI Safety & Evaluation › LLM Evaluation Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/online-evaluation

Offline Evaluation covered in the previous lesson safely checks a candidate before any real user sees it. This lesson covers Online Evaluation the next step after passing that safe check testing a candidate against real live user traffic to confirm it genuinely works.

![Real live user traffic flowing through the system online evaluation measuring real outcomes directly from that traffic a confident evidence-based decision about a full rollout](../images/online-evaluation/1785953095677-541063126.png)

*This is exactly what online evaluation provides: confirmation based on real live user behavior after a candidate has already passed a safe offline check.*

---

## 1. Introduction

### 1.1 What is it?

Online Evaluation measures the quality of an LLM system while it serves real users in production. A candidate that already passed offline evaluation gets a small and controlled share of live traffic. Its results are then compared with the current version on signals that only real usage can produce.

Offline evaluation asks a fixed question set. Online evaluation asks real users with real phrasing and real goals. For an LLM product the useful online signals fall into five groups.

| Signal type | Examples | What it tells you |
|---|---|---|
| Explicit feedback | Thumbs up or down / star rating / a written comment | Direct user opinion but only a small share of users ever give it |
| Implicit behaviour | Regenerate clicks / copying the answer / rephrasing the same question / leaving the chat | Strong hints of satisfaction or frustration without asking the user anything |
| Business outcome | Ticket solved without a human agent / task completed / purchase made | The result the product actually exists for |
| Automated scores on live samples | An LLM judge or rule checks run on a sampled slice of real conversations | Quality on real inputs without waiting for user feedback |
| Guardrail metrics | p95 latency / cost per request / error rate / safety flags | Things that must not get worse while the main metric improves |

### 1.2 Why does it exist?

Offline Evaluation covered in the previous lesson uses a fixed safe test set no real users. Online Evaluation exists because real live traffic can reveal behavior a fixed test set could never fully capture.

### 1.3 Why should you learn it?

Every serious AI product changes its prompts models and retrieval settings often. An offline score alone cannot prove that a change helps real users. Online evaluation is how teams get that proof without risking every user at once. It builds directly on A/B Testing from Production Machine Learning and Continuous Evaluation from Deployment and LLMOps.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A new product passes lab testing successfully but a limited real-world pilot with actual customers still reveals things the lab could never predict. Online evaluation gives a model candidate that same real-world pilot after it has already passed a safe offline check.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An edtech support bot passed offline evaluation with 92 percent on its test set. On live traffic many students wrote in Hinglish and pasted text copied from screenshots. The fixed test set had almost none of these. In the first two days the regenerate rate for the candidate rose from 8 percent to 15 percent. Because only 5 percent of users saw the candidate the team rolled it back within hours and added those real examples to the offline set.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Offline Evaluation covered in the previous lesson is safe but limited to a fixed test set. Online Evaluation is needed to confirm a candidate genuinely works with real live unpredictable user behavior.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Traffic share | The percentage of real live traffic routed to the candidate being tested |
| Control and candidate | Control is the current production version. Candidate is the new version being tested |
| Sticky assignment | The same user always sees the same variant for the whole test so the experience stays consistent |
| Primary metric | The one outcome decided before the test that decides success such as thumbs up rate or escalation rate |
| Guardrail metric | A metric that must not get worse such as latency or cost even if the primary metric improves |
| Statistical significance | Evidence that the difference between variants is unlikely to be random noise |
| Rollout decision | The choice to expand hold or roll back the candidate based on online results |

### 3.2 Fundamental principles

Offline Evaluation covered in the previous lesson uses a fixed safe test set no real users. Online Evaluation uses real live traffic revealing behavior a fixed set could never capture.

![Offline Evaluation covered in the previous lesson using a fixed safe test set no real users compared with Online Evaluation using real live traffic revealing behavior a fixed set could never capture](../images/online-evaluation/1785952924054-47438493.png)

*This comparison shows exactly why online evaluation matters as a second step after a candidate has already passed a safe offline check.*

### 3.3 Important components

- Traffic routing that sends a deliberately limited share of users to the candidate usually by hashing the user ID.
- Event logging that tags every request with its variant and joins later feedback events to it.
- A metrics job that computes the primary and guardrail metrics per variant and runs a significance test.
- A/B Testing from Production Machine Learning which is the most common way to run this comparison.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A candidate that passed offline evaluation is ready for a limited test.
> - A small share of real traffic is routed to that candidate.
> - Real user outcomes are measured and compared against the existing version.
> - A confident evidence-based decision is made about a full rollout.

### 4.2 Internal processing

A candidate that passed offline evaluation gets a small share of real traffic real user outcomes get measured and compared against the existing version and a confident rollout decision follows.

Teams rarely jump straight to a full A/B test. They usually move through three stages of increasing exposure.

| Strategy | How it works | User exposure | Best for |
|---|---|---|---|
| Shadow mode | The candidate receives a copy of real requests but its answers are only logged and never shown | None | Catching crashes latency and cost problems and comparing answers with an LLM judge |
| Canary release | A small share such as 1 percent then 5 percent of users see the candidate while guardrails are watched | Small | Catching serious failures early before many users are affected |
| A/B test | Users are split at random with sticky assignment and a primary metric is compared with a significance test | Planned share such as 10 or 50 percent | Proving the candidate is actually better for users |

![A candidate that passed offline evaluation ready for a limited test a small share of real traffic routed to that candidate real user outcomes measured and compared against the existing version a confident evidence-based decision made about a full rollout](../images/online-evaluation/1785952928038-980279074.png)

*This flow is exactly the practical process behind safely confirming a candidate's quality using real live user traffic.*

### 4.3 Data flow

Every request is tagged with its variant name when it is routed. The prompt and response and latency and cost are logged with that tag. Feedback such as a thumbs down or a regenerate click arrives later as a separate event carrying the same request ID. A scheduled job joins these events to the requests and computes each metric per variant. A significance test then shows whether the gap between control and candidate is real or just noise.

![Why online evaluation matters after offline evaluation passes including revealing real-world behavior a fixed offline test set could never capture confirming a candidate actually improves real user outcomes and limiting exposure by testing on only a small share of traffic first](../images/online-evaluation/1785952933395-328311162.png)

*Recognizing these benefits together is exactly why online evaluation is the necessary second step even after a strong offline result.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A candidate approved after passing offline evaluation covered earlier has a small percentage of real traffic routed to it deliberately. Real user outcomes are tracked and compared against the existing version and a full rollout decision is made based on genuine real-world evidence.

![A candidate approved after passing offline evaluation covered earlier a small percentage of real traffic routed to this candidate deliberately real user outcomes tracked and compared against the existing version a full rollout decision made based on genuine real-world evidence](../images/online-evaluation/1785952944293-819245432.png)

*This end-to-end view is exactly how online evaluation confirms a candidate is genuinely ready for a full rollout.*

### 5.2 Component interaction

- The next lesson covers Reference-Based Evaluation which compares output against a known correct answer.
- This directly follows Offline Evaluation covered in the previous lesson.
- It connects to A/B Testing from Production Machine Learning and Prompt A/B Testing covered later in Prompt Evaluation.
- It feeds Continuous Evaluation and Feedback Loops from Deployment and LLMOps since live failures become new offline test cases.

### 5.3 Scalability considerations

Starting with a small traffic share limits risk while a candidate is validated before gradually increasing it as confidence grows similar to the traffic splitting covered earlier with Model Endpoints.

### 5.4 Where it fits in production

Online Evaluation runs after Offline Evaluation passes and before a full rollout forming the second half of a two-stage evaluation gate.

---

## 6. Examples

### 6.1 Beginner example

A food delivery app's support bot gets a new system prompt that asks the model to confirm the order ID before answering. Five percent of users are assigned to the new prompt by hashing their user ID. The primary metric is the share of chats that needed a human agent. After one week it is 18 percent for the old prompt and 14 percent for the new one. With a few thousand chats in each group the gap is large enough to trust so the team expands the new prompt to 25 percent.

### 6.2 Intermediate example

A team wants to replace a large model with a cheaper smaller one. First they run the small model in shadow mode for three days on copies of real requests. An LLM judge compares both answers and finds the small model wins or ties on 91 percent of samples while costing much less. Only then do they start an A/B test on 10 percent of users. Escalation rate is the primary metric while p95 latency and safety flags are guardrails that can stop the test early.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A bank's customer chat assistant launches a new retrieval setup. It first runs in shadow mode for a week. Then a canary sends 2 percent of logged in users to it while the team watches error rate and complaint tags every hour. After the guardrails stay flat the share grows to 10 percent and then 50 percent for a two week A/B test. The candidate is rolled out to everyone only after the resolution rate improves with a p-value below 0.05.

---

## 7. Code Implementation

### 7.1 Complete implementation

The program below simulates an A/B test on 20000 users. It uses sticky hash based assignment so the same user always lands in the same variant. It then checks whether the candidate's thumbs up rate is really higher using a two proportion z-test written with only the standard library.

```python
import hashlib
import math
import random


def assign_variant(user_id, candidate_percent=10, salt="prompt-v2-test"):
    digest = hashlib.sha256(f"{salt}:{user_id}".encode()).hexdigest()
    bucket = int(digest, 16) % 100
    return "candidate" if bucket < candidate_percent else "control"


def two_proportion_z_test(success_a, total_a, success_b, total_b):
    p_a = success_a / total_a
    p_b = success_b / total_b
    pooled = (success_a + success_b) / (total_a + total_b)
    se = math.sqrt(pooled * (1 - pooled) * (1 / total_a + 1 / total_b))
    z = (p_b - p_a) / se
    p_value = math.erfc(abs(z) / math.sqrt(2))
    return p_a, p_b, z, p_value


if __name__ == "__main__":
    rng = random.Random(42)
    true_thumbs_up_rate = {"control": 0.70, "candidate": 0.74}
    stats = {"control": [0, 0], "candidate": [0, 0]}

    for user_number in range(20000):
        variant = assign_variant(f"user-{user_number}", candidate_percent=50)
        liked = rng.random() < true_thumbs_up_rate[variant]
        stats[variant][0] += int(liked)
        stats[variant][1] += 1

    print("same user same variant:", assign_variant("user-7") == assign_variant("user-7"))
    print("control:", stats["control"], "candidate:", stats["candidate"])
    p_a, p_b, z, p_value = two_proportion_z_test(*stats["control"], *stats["candidate"])
    print(f"control rate {p_a:.3f} candidate rate {p_b:.3f}")
    print(f"z = {z:.2f} p-value = {p_value:.4f}")
    print("ship candidate" if p_value < 0.05 and p_b > p_a else "keep testing")
```

Running it prints the following. The candidate's true rate in the simulation is 4 points higher and the test detects it clearly.

```text
same user same variant: True
control: [6947, 9965] candidate: [7404, 10035]
control rate 0.697 candidate rate 0.738
z = 6.39 p-value = 0.0000
ship candidate
```

In practice you rarely hand write the test. The statsmodels library gives the same z value for the same counts.

```python
from statsmodels.stats.proportion import proportions_ztest

successes = [7404, 6947]
totals = [10035, 9965]
z, p_value = proportions_ztest(successes, totals)
print(f"z = {z:.2f} p-value = {p_value:.2e}")
```

```text
z = 6.39 p-value = 1.67e-10
```

Real logs also carry implicit signals. This second example turns a small production log into the online metrics from the table in section 1.

```python
production_log = [
    {"id": 1, "variant": "control", "feedback": "up", "regenerated": False, "escalated": False},
    {"id": 2, "variant": "control", "feedback": None, "regenerated": True, "escalated": False},
    {"id": 3, "variant": "control", "feedback": "down", "regenerated": False, "escalated": True},
    {"id": 4, "variant": "control", "feedback": None, "regenerated": False, "escalated": False},
    {"id": 5, "variant": "candidate", "feedback": "up", "regenerated": False, "escalated": False},
    {"id": 6, "variant": "candidate", "feedback": "up", "regenerated": False, "escalated": False},
    {"id": 7, "variant": "candidate", "feedback": None, "regenerated": True, "escalated": False},
    {"id": 8, "variant": "candidate", "feedback": None, "regenerated": False, "escalated": False},
]


def online_metrics(log, variant):
    rows = [r for r in log if r["variant"] == variant]
    rated = [r for r in rows if r["feedback"] is not None]
    return {
        "requests": len(rows),
        "thumbs_up_rate": sum(r["feedback"] == "up" for r in rated) / len(rated),
        "feedback_coverage": len(rated) / len(rows),
        "regenerate_rate": sum(r["regenerated"] for r in rows) / len(rows),
        "escalation_rate": sum(r["escalated"] for r in rows) / len(rows),
    }


if __name__ == "__main__":
    for variant in ["control", "candidate"]:
        print(variant, online_metrics(production_log, variant))
```

```text
control {'requests': 4, 'thumbs_up_rate': 0.5, 'feedback_coverage': 0.5, 'regenerate_rate': 0.25, 'escalation_rate': 0.25}
candidate {'requests': 4, 'thumbs_up_rate': 1.0, 'feedback_coverage': 0.5, 'regenerate_rate': 0.25, 'escalation_rate': 0.0}
```

### 7.2 Code explanation

- assign_variant hashes a salt plus the user ID into a bucket from 0 to 99. The same user always gets the same bucket so their experience never flips between versions.
- Changing the salt for every new experiment reshuffles users so one test does not bias the next.
- two_proportion_z_test compares two success rates. A p-value below 0.05 means a gap this large would rarely appear by chance alone.
- online_metrics shows why feedback coverage matters. Only half the requests were rated so the thumbs up rate rests on just two answers per variant here.

### 7.3 Best coding practices

- Assign variants per user and not per request. Per request random choice lets one user see both versions and mixes their feedback.
- Decide the primary metric and the sample size before the test starts and do not stop early the first time the p-value dips below 0.05.
- Start with a small traffic share and expand gradually only as guardrails stay healthy.
- Only run online evaluation on a candidate that has already passed offline evaluation covered in the previous lesson.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Experimentation and feature flag platforms such as GrowthBook (open source) and Statsig and LaunchDarkly handle sticky assignment and gradual rollouts.
- LLM observability tools such as Langfuse and LangSmith and Arize Phoenix record traces and user feedback scores for each response.
- statsmodels provides proportions_ztest and related tests for comparing variant metrics.

### 8.2 Frameworks

Model Endpoints from Deployment and LLMOps support the traffic splitting needed to send a share of requests to a candidate. API gateways and service meshes can do the same at the network level.

### 8.3 Tools

Dashboards built with the tools from Data Cleaning and Data Visualization show live per variant comparisons so the team can spot a guardrail breach quickly.

### 8.4 When to use each

Use Offline Evaluation first for a safe initial check and Online Evaluation second to confirm real-world performance before a full rollout.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Reveals real-world behavior a fixed offline test set could never capture.
- Confirms a candidate actually improves real user outcomes not just a test score.

### 9.2 Drawbacks

- Online evaluation carries some real-world risk even at a small traffic share.
- It takes real time to gather enough data. Small improvements of one or two points can need tens of thousands of users per variant.
- Explicit feedback is biased since unhappy users rate more often than happy ones.
- A novelty effect can make a new version look better in the first few days only.

### 9.3 Trade-offs

Online evaluation trades some real-world exposure for genuine confidence that offline testing alone cannot fully provide.

### 9.4 Common mistakes

- Skipping offline evaluation covered in the previous lesson and jumping straight to a large online test.
- Checking the result every day and stopping as soon as it looks significant. This peeking greatly raises the chance of a false win.
- Judging the test on thumbs up rate alone while latency or cost quietly gets worse.
- Expanding traffic share too quickly before enough real data confirms the candidate actually works well.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice passes offline evaluation first and then validates with shadow mode or a small canary before a full A/B test. The primary metric and guardrails are written down before the test begins.

### 10.2 Optimization techniques

Expand traffic share gradually only as real user data confirms a candidate is performing well.

### 10.3 Performance recommendations

Define clear success metrics for online evaluation ahead of time avoiding a subjective after-the-fact judgment.

---

## 11. Real Company Usage

### 11.1 Netflix

Netflix runs most product changes including new recommendation algorithms as online A/B tests on its own experimentation platform. Its engineers have described this process in detail on the Netflix Tech Blog.

### 11.2 Microsoft

Microsoft's Experimentation Platform team has published widely on online controlled experiments. Ronny Kohavi who led that group co-wrote Trustworthy Online Controlled Experiments which is the standard reference book on this topic.

### 11.3 GitHub Copilot

GitHub researchers reported in 2022 that the acceptance rate of Copilot's suggestions predicted how productive developers felt better than other usage measures. Acceptance rate is a classic implicit online signal for an LLM product.

### 11.4 ChatGPT

ChatGPT shows thumbs up and thumbs down buttons on its answers and sometimes asks users to pick the better of two responses. This is explicit feedback collected from live usage.

### 11.5 LMArena

LMArena (earlier called Chatbot Arena) shows users two anonymous models side by side and asks them to vote for the better answer. Live human votes are turned into a public leaderboard of models.

### 11.6 Production architecture

A typical production architecture has a feature flag service for sticky assignment and a logging pipeline that tags every request with its variant. A metrics job joins feedback to requests and computes primary and guardrail metrics per variant. A dashboard and an alert on guardrails decide whether the rollout expands holds or rolls back.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Plan out an online evaluation strategy for a candidate that already passed offline evaluation.

### 12.2 Step-by-step implementation

1. Define a small initial traffic share for the candidate.
2. Define clear success metrics for comparing the candidate against the existing version.
3. Describe how you would decide whether to expand hold or roll back the candidate.
4. Explain how this connects to A/B Testing covered earlier.

### 12.3 Production-ready approach

A production-ready approach starts with a small traffic share defines clear success metrics upfront and expands only based on real confirmed results.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is misconfigured traffic routing that sends far more traffic to the candidate than intended. Another is random assignment per request so one user sees both versions and the comparison gets mixed up.

### 13.2 Debugging techniques

When online results look surprising first check that the actual traffic split matches the configured one. Then run an A/A test where both groups get the same version. If an A/A test shows a significant difference the pipeline itself is broken.

### 13.3 Monitoring

Monitor real user outcomes for the candidate closely throughout an online evaluation watching for any early sign of a problem.

### 13.4 Logging

Log which version candidate or existing served each request supporting accurate comparison afterward.

### 13.5 Security

Ensure a candidate under online evaluation still meets the same security requirements as the existing production version.

### 13.6 Cost optimization

A small initial traffic share limits the cost of a candidate that turns out to be worse than expected.

---

## 14. Summary

### 14.1 Key takeaways

- Online Evaluation checks a candidate against real live user traffic after it passes offline evaluation.
- Useful signals include explicit feedback and implicit behaviour and business outcomes and judge scores on live samples.
- Shadow mode and canary releases and A/B tests expose users step by step.
- Sticky assignment and a significance test make the comparison trustworthy.

### 14.2 Important points to remember

- Only run online evaluation after a candidate has passed offline evaluation.
- Start with a small traffic share and expand gradually based on real results.
- The next lesson covers Reference-Based Evaluation comparing output against a known correct answer.

### 14.3 Quick revision

Online Evaluation tests a candidate against real live user traffic on a small controlled share confirming genuine real-world performance after it already passed offline evaluation. The next lesson covers Reference-Based Evaluation comparing output against a known correct answer.

