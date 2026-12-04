# Prompt A/B Testing

*AI Engineer › AI Safety & Evaluation › Prompt Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/prompt-a-b-testing

Cost Efficiency covered in the previous lesson closed the Agent Evaluation module. This lesson opens Prompt Evaluation with Prompt A/B Testing. You first met the idea in A/B Testing Prompts in the Prompting and APIs course. Here the focus is on running the test correctly: how to split users and choose metrics and how many users you need and how to read the result without fooling yourself.

![Two candidate prompt versions both genuinely plausible choices prompt A/B testing comparing them directly on real live traffic real evidence for which prompt actually performs better with genuine users](../images/prompt-a-b-testing/1785966301852-787765734.png)

*This is exactly what prompt A/B testing provides: real evidence from genuine users for which of two candidate prompts actually performs better.*

---

## 1. Introduction

### 1.1 What is it?

Prompt A/B Testing is a controlled experiment on live traffic. Users are randomly split into groups. Group A gets the current prompt and group B gets the new one. Everything else stays the same including the model and the tools. After enough users you compare an agreed metric such as resolution rate between the groups and use a statistical test to decide whether the difference is real or just noise.

### 1.2 Why does it exist?

Offline Evaluation covered earlier scores a prompt on a fixed test set. That catches obvious breakage but it cannot tell you how real users react. Do they ask fewer follow up questions? Do they escalate to a human less often? Prompt A/B Testing exists to measure those real behaviour effects. Randomisation makes sure the only systematic difference between the groups is the prompt.

### 1.3 Why should you learn it?

Prompt changes are cheap to make and easy to argue about. A/B tests settle those arguments with evidence. Getting the details wrong leads to confident wrong decisions. Stopping early and splitting by request instead of by user and changing the metric after seeing results are the usual mistakes. This lesson teaches the parts that make an A/B result trustworthy.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A chai stall owner wants to know if a new menu board sells more masala chai. If he shows the new board only on Sundays he cannot tell whether sales rose because of the board or because of Sunday crowds. If he flips a coin each morning to pick the board he can compare fairly. Random assignment is what turns a hunch into evidence.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A Bengaluru edtech team had two prompts for its doubt solving assistant. One gave short answers and one gave step by step answers. Offline both scored about the same. The team split students by user id and measured how many doubts were marked solved without a follow up. After two weeks and about 8000 students the step by step prompt solved about 3 points more doubts and the difference was statistically significant.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Fixed test sets and team opinion cannot predict how thousands of real users will respond. A randomised test on live traffic is the only direct way to measure that. Statistics then tells you whether the difference you see is likely to repeat.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Variant | One version of the prompt in the experiment. A is usually the current control and B is the challenger |
| Randomisation unit | What gets assigned to a variant. Usually the user so the same person always sees the same prompt |
| Primary metric | The single metric chosen before the test that decides the winner |
| Guardrail metrics | Metrics that must not get worse such as latency and cost and safety flags |
| Minimum detectable effect | The smallest improvement the test is sized to detect |
| p-value | The chance of seeing a difference at least this large if the two prompts were truly equal |
| Statistical power | The chance the test detects a real effect of the planned size. 80 percent is common |

### 3.2 Fundamental principles

Three principles make the test fair. Assign by user with a stable hash so nobody bounces between prompts. Fix the primary metric and the sample size before starting. Change only one thing between variants. If B also uses a different model or temperature you cannot tell which change caused the result.

![Offline Evaluation covered earlier checking a prompt against a fixed safe test set compared with Prompt A/B Testing comparing two prompt versions directly on real live user traffic](../images/prompt-a-b-testing/1785966303874-200966328.png)

*This comparison shows exactly why prompt A/B testing runs as a second real-world step after Offline Evaluation covered earlier.*

### 3.3 Important components

- Two prompt variants stored with version ids.
- A stable assignment function that maps each user id to a variant.
- Logging of variant id with every response and every outcome event.
- A primary metric and guardrail metrics defined in advance.
- A statistical test and a planned sample size.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Write down the hypothesis and the primary metric and guardrails and the minimum detectable effect.
> - Compute the users needed per variant.
> - Ramp B to a small share of users to check for errors and then to the planned split.
> - Collect outcomes until the planned sample size is reached without stopping early.
> - Run the statistical test and check guardrails and then roll out or roll back.

### 4.2 Internal processing

When a request arrives the service hashes the user id with the experiment name. It picks the variant from the bucket and loads that prompt. It logs the variant id with the response. Outcome events such as thumbs up or ticket closed or human escalation are logged with the same user id. They are joined to the variant later for analysis.

![Two candidate prompt versions ready for real comparison real traffic split with each version handling a portion of genuine requests real outcomes from each version measured and compared directly the prompt version with genuinely better real results getting chosen for a full rollout](../images/prompt-a-b-testing/1785966305494-430621932.png)

*This flow is exactly the practical process behind choosing between two prompt versions using genuine real-world evidence.*

### 4.3 Data flow

Requests flow through the assignment function to one of two prompt versions and then to the same model. Responses and outcome events flow into an event store tagged with experiment and variant. An analysis job counts successes and users per variant and computes the p-value and confidence interval. It also checks guardrail metrics before anyone decides.

![Why prompt A/B testing matters for choosing between genuinely plausible options including revealing which prompt actually performs better with real users not just in theory applying the same rigorous A/B Testing concept covered earlier specifically to prompt design and removing guesswork from a choice that otherwise relies on subjective intuition](../images/prompt-a-b-testing/1785966307275-241748855.png)

*Recognizing these benefits together is exactly why prompt A/B testing settles a genuinely close prompt design decision with real evidence.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The usual architecture puts the prompt behind a feature flag or remote config service. The service returns variant A or B per user. The application logs the variant with every LLM call and every outcome. An experimentation platform or a notebook reads those logs and reports the result.

![A team choosing between two genuinely plausible prompt versions real traffic split between the two versions each handling genuine user requests real outcomes like accuracy or satisfaction measured for each version separately the version with genuinely stronger real results chosen for a full rollout](../images/prompt-a-b-testing/1785966309054-239451341.png)

*This end-to-end view is exactly how prompt A/B testing settles a genuine choice between two candidate prompts using real evidence.*

### 5.2 Component interaction

- The next lesson covers Prompt Benchmarking. In practice you benchmark offline first and only A/B test the prompts that pass.
- This applies A/B Testing from Machine Learning Fundamentals and A/B Testing Prompts from Prompting and APIs covered earlier and adds the statistics needed to trust the result.
- Online Evaluation covered earlier described scoring on live traffic in general. A/B testing is its controlled form with a randomised comparison group.

### 5.3 Scalability considerations

Small effects need many users. Detecting a lift from 70 to 73 percent at the usual settings needs about 3550 users per variant. Low traffic products should test bigger changes or use a more sensitive metric. Start B at a small share for safety and then move to the planned split for the main test.

### 5.4 Where it fits in production

Prompt A/B testing comes after offline checks such as Offline Evaluation and Prompt Benchmarking and Prompt Regression Testing. It is the final step before a full rollout. It usually runs for at least one full week so weekday and weekend users are both included.

---

## 6. Examples

### 6.1 Beginner example

Your current prompt resolves 70 percent of chats. You want to detect a 3 point lift to 73 percent with 5 percent significance and 80 percent power. The standard formula gives about 3550 users per variant. With 1000 chats a day split evenly you need about a week. You then compare the two resolution rates with a two proportion z-test.

### 6.2 Intermediate example

Suppose B wins on resolution rate by 3 points but its average answer is twice as long. Latency is a guardrail metric and it rises by 40 percent. The team decides the gain is not worth the slower replies. It shortens B and runs a new test. Guardrails stop a narrow win from hurting the overall product.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A customer support team uses its feature flag service to serve prompt versions as remote config. Every prompt change goes through offline checks first and then a one week A/B test on 50 percent of users. The result is reviewed with resolution rate as the primary metric and with cost and latency and safety flags as guardrails.

---

## 7. Code Implementation

### 7.1 Complete implementation

The code assigns users with a stable hash and computes the sample size needed. It simulates a test where B truly resolves 73 percent against A's 70 percent and runs a two proportion z-test. The simulation uses a fixed random seed so the output is repeatable. In a real test the outcomes come from your logs.

```python
import hashlib
import math

import numpy as np
from scipy.stats import norm

PROMPTS = {
    "A": "You are a support assistant. Answer in under 80 words.",
    "B": "You are a support assistant. Restate the problem in one line. Then give numbered steps.",
}


def assign_variant(user_id, experiment="support-prompt-v2"):
    bucket = int(hashlib.sha256(f"{experiment}:{user_id}".encode()).hexdigest(), 16) % 100
    return "A" if bucket < 50 else "B"


def sample_size_per_arm(p_base, lift, alpha=0.05, power=0.8):
    z_alpha = norm.ppf(1 - alpha / 2)
    z_power = norm.ppf(power)
    p_new = p_base + lift
    variance = p_base * (1 - p_base) + p_new * (1 - p_new)
    return math.ceil((z_alpha + z_power) ** 2 * variance / lift ** 2)


def two_proportion_test(s_a, n_a, s_b, n_b):
    p_a, p_b = s_a / n_a, s_b / n_b
    pooled = (s_a + s_b) / (n_a + n_b)
    se = math.sqrt(pooled * (1 - pooled) * (1 / n_a + 1 / n_b))
    z = (p_b - p_a) / se
    return p_a, p_b, z, 2 * norm.sf(abs(z))


if __name__ == "__main__":
    print("user_42 gets", assign_variant("user_42"), "and again", assign_variant("user_42"))
    print("Users needed per variant to detect 70% -> 73%:", sample_size_per_arm(0.70, 0.03))

    rng = np.random.default_rng(7)
    true_resolution = {"A": 0.70, "B": 0.73}
    counts = {"A": [0, 0], "B": [0, 0]}
    for i in range(8000):
        variant = assign_variant(f"user_{i}")
        counts[variant][1] += 1
        counts[variant][0] += int(rng.random() < true_resolution[variant])

    (s_a, n_a), (s_b, n_b) = counts["A"], counts["B"]
    p_a, p_b, z, p_value = two_proportion_test(s_a, n_a, s_b, n_b)
    print(f"A: {s_a}/{n_a} resolved = {p_a:.3f}")
    print(f"B: {s_b}/{n_b} resolved = {p_b:.3f}")
    print(f"z = {z:.2f}, p-value = {p_value:.4f}")
    print("Ship B" if p_value < 0.05 and p_b > p_a else "No clear winner yet")

```

Running it prints:

```text
user_42 gets B and again B
Users needed per variant to detect 70% -> 73%: 3551
A: 2819/4034 resolved = 0.699
B: 2903/3966 resolved = 0.732
z = 3.29, p-value = 0.0010
Ship B
```

### 7.2 Code explanation

- assign_variant hashes the experiment name with the user id so the same user always lands in the same group. Changing the experiment name reshuffles users for the next test.
- sample_size_per_arm uses the standard normal approximation. About 3550 users per arm are needed to reliably detect a 3 point lift from 70 percent.
- two_proportion_test pools the two rates to compute a z score and a two sided p-value with scipy.
- With about 4000 users per arm the simulated lift of 3.3 points gives a p-value of 0.001 so the decision is to ship B.
- Real tests also check guardrail metrics before rolling out.

### 7.3 Best coding practices

- Assign by user id with a hash and never by a coin flip per request.
- Log the variant id with every response and every outcome event.
- Decide the primary metric and sample size before launch and do not stop early when the result first looks good.
- Change only the prompt between variants and keep model and temperature and tools identical.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Experimentation and feature flag platforms such as GrowthBook and Statsig and LaunchDarkly and Optimizely handle user assignment and metric analysis. GrowthBook is open source.
- Prompt management tools such as Langfuse let you store prompt versions with labels and fetch a label per user so each variant's traces and scores can be compared.
- Experiment Tracking covered earlier in Machine Learning Fundamentals is the offline counterpart for logging results per prompt version.

### 8.2 Frameworks

For the analysis itself scipy and statsmodels provide the z-test and confidence intervals. statsmodels has proportions_ztest and power analysis helpers so you do not need to code the formulas by hand.

### 8.3 Tools

A shared experiment dashboard should show users per variant and the primary metric with its confidence interval and the p-value and every guardrail metric. A sample ratio check is also useful. If you planned a 50 50 split but see 55 45 the assignment or logging is broken.

### 8.4 When to use each

Use Prompt Benchmarking and regression tests to filter candidates offline. Use Prompt A/B Testing only for the few candidates that pass and when the decision depends on real user behaviour.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Measures the effect of a prompt on real user behaviour and not just test set scores.
- Randomisation removes bias from time of day and user mix and other changes.
- Gives a clear decision rule agreed before the data arrives.

### 9.2 Drawbacks

- Needs enough traffic. Small products may wait weeks to detect small effects.
- Some users get the worse prompt during the test.
- Results can be fooled by early stopping and by checking many metrics and picking the one that looks good.

### 9.3 Trade-offs

A/B testing trades time and some user exposure for trustworthy evidence. Testing bigger and bolder changes gives clearer answers faster. Tiny wording tweaks often need more users than you have.

### 9.4 Common mistakes

- Peeking every day and stopping as soon as p drops below 0.05. This inflates false positives.
- Randomising per request so the same user sees both prompts.
- Changing the model or temperature together with the prompt.
- Choosing the success metric after looking at the results.

---

## 10. Best Practices

### 10.1 Industry standards

Mature experimentation teams agree the metric and sample size and duration before launch. They run sample ratio checks and treat guardrail regressions as blockers. The book Trustworthy Online Controlled Experiments by Ron Kohavi and Diane Tang and Ya Xu is the standard reference.

### 10.2 Optimization techniques

Use a primary metric that is sensitive and closely tied to value such as resolved without follow up. Pre register the test plan in a short document. If you must look early use a sequential testing method designed for it.

### 10.3 Performance recommendations

Run tests for at least one full weekly cycle. Report the effect with a confidence interval and not only a p-value so readers see how big the gain might be.

---

## 11. Real Company Usage

### 11.1 Microsoft Bing

Microsoft's experimentation team has written publicly about Bing running large numbers of controlled experiments. In one well known case a small change to how ad headlines were shown was tested and raised revenue by about 12 percent. It became a standard example that small changes can have large measured effects.

### 11.2 Chatbot Arena

LMArena which began as LMSYS Chatbot Arena shows real users two anonymous model answers side by side and asks which is better. It collects these blind pairwise votes from very large numbers of people. It shows how live preference comparisons can rank model and prompt choices.

### 11.3 Langfuse

Langfuse is an open source LLM engineering platform. Its prompt management feature lets you label prompt versions and fetch a version per user. Its documentation describes using labels for prompt A/B tests so each trace carries its prompt version for later comparison.

### 11.4 GrowthBook

GrowthBook is an open source feature flag and experimentation platform. A prompt version can be served as a feature value and its statistics engine reports results per variant with guardrail metrics.

### 11.5 Statsig

Statsig is an experimentation platform that supports feature gates and dynamic configs. Teams use dynamic configs to hold prompt text or model settings and compare variants on product metrics.

### 11.6 LaunchDarkly

LaunchDarkly offers AI Configs for managing prompts and model settings as flags. Teams can roll out a new prompt to a percentage of users and compare metrics between versions.

### 11.7 Production architecture

A typical setup stores prompts as versioned configs and assigns users with a stable hash through a flag service. It logs variant ids with every call and outcome and analyses results with a pre agreed metric and guardrails and sample size.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Design and simulate a prompt A/B test for a FAQ assistant.

### 12.2 Step-by-step implementation

1. Write two prompt variants that differ only in the instruction you want to test.
2. Choose a primary metric such as answered without follow up and two guardrails such as latency and cost.
3. Compute the sample size for a 3 point lift from your current rate.
4. Simulate outcomes with the code above and run the z-test and then write a one paragraph decision with the confidence interval.

### 12.3 Production-ready approach

A production ready approach serves prompts through a flag service with user level hashing. It logs variant with every event and pre registers metric and sample size. It runs at least a week and checks the sample ratio and guardrails before any rollout.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is the sample ratio mismatch. A 50 50 test shows 53 47 users because one variant crashes more or its events are not logged. Any result from such a test is unreliable until the cause is fixed.

### 13.2 Debugging techniques

If results look odd check four things first. Is assignment stable per user? Are the user counts per variant as planned? Is every outcome event tagged with the variant? Did anything else change during the test such as the model version?

### 13.3 Monitoring

Watch error rates and guardrail metrics for both variants daily during the test so a broken variant can be stopped early. Watching errors is safe. Stopping because the primary metric looks good is not.

### 13.4 Logging

Log experiment name and variant id and prompt version and user id with every LLM call. Log outcome events with the same user id so they can be joined back.

### 13.5 Security

Run the new prompt through safety and prompt injection checks before exposing users. Include a safety flag rate as a guardrail metric in the test.

### 13.6 Cost optimization

Keep the test only as long as planned and use the smallest exposure that still reaches the sample size. Kill a variant early if guardrails such as cost per conversation jump.

---

## 14. Summary

### 14.1 Key takeaways

- Prompt A/B Testing randomly splits users between prompt versions and compares an agreed metric.
- Assign by user and change one thing and fix the metric and sample size in advance.
- Use a statistical test and guardrail metrics before rolling out.

### 14.2 Important points to remember

- Do not stop the test early because the result looks good.
- Small effects need thousands of users per variant.
- The next lesson covers Prompt Benchmarking which scores prompts on a fixed standard test set.

### 14.3 Quick revision

Prompt A/B Testing compares prompt versions on randomly split live users using a pre chosen metric and a planned sample size and a statistical test with guardrails. It answers how real users respond and not just how a test set scores. The next lesson covers Prompt Benchmarking which scores prompts on a fixed standard test set.

