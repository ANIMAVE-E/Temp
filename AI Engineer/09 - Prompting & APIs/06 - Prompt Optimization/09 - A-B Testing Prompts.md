# A/B Testing Prompts

*AI Engineer › Prompting & APIs › Prompt Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/a-b-testing-prompts

The previous lesson covered latency optimization. This lesson covers A/B testing prompts. You compare two prompt versions on real live traffic and use real user outcomes to decide which one performs better.

![Prompt version A and prompt version B with real traffic split between them resulting in a winner decided by real user outcomes](../images/a-b-testing-prompts/1785883223550-460501996.png)

*This is exactly what A/B testing prompts does: splitting real traffic between two versions and letting actual user outcomes decide the winner.*

---

## 1. Introduction

### 1.1 What is it?

A/B testing prompts means running two prompt versions at the same time on real live traffic. Users are split at random between version A (the current prompt) and version B (the proposed change). You then compare a measured outcome such as thumbs up rate or escalation rate to decide which version is better.

### 1.2 Why does it exist?

A/B testing exists because offline evaluation against a fixed test set while valuable cannot always predict how a prompt will perform against the full variety and unpredictability of real users.

### 1.3 Why should you learn it?

For high-stakes prompt changes A/B testing provides the strongest possible evidence that a change genuinely improves real-world outcomes not just performance on a fixed test set.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A store testing two different window displays with real customers then measuring which one actually draws more people in is far more reliable than guessing which display looks better in a meeting. A/B testing prompts applies that same real-world comparison to a prompt change.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's offline evaluation showed a new prompt version performing better on their test set but real users actually preferred the original version once deployed. Running a proper A/B test before a full rollout would have caught this discrepancy earlier.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Prompt evaluation covered in an earlier category module tests against a fixed set before deployment. A/B testing extends that confidence into real live production traffic catching what offline testing alone might miss.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| A/B test | A controlled comparison of two versions using real live traffic |
| Control and treatment | Version A is the current prompt (control) and version B is the proposed change (treatment) |
| Sticky assignment | The same user always lands in the same variant for the whole test |
| Success metric | A specific measurable outcome used to determine a winner |
| Guardrail metric | A metric that must not get worse such as latency or cost or safety flags |
| Statistical significance | Confidence that an observed difference is real and not due to random chance |
| p-value | The probability of seeing a difference this large if the two versions were truly equal. Below 0.05 is the common cut off |
| Sample size | How many users each variant needs before the result can be trusted |

### 3.2 Fundamental principles

Offline evaluation tests a prompt against a fixed set before launch. A/B testing instead compares versions live with real users and real traffic.

Three ideas make a live comparison fair. First the split must be random so that both groups contain the same mix of users. Second the assignment must be sticky so one person does not bounce between versions. Third the decision must use a statistical test and not a glance at two percentages. With six users 50% against 100% looks like a huge win but it can easily be pure chance. With 4,000 users per variant a three point gap can be real.

![Offline evaluation testing against a fixed set before launch compared with A/B testing comparing versions live with real users and real traffic](../images/a-b-testing-prompts/1785883225860-362074809.png)

*This comparison shows exactly why A/B testing can catch real-world performance differences that offline evaluation alone might miss.*

### 3.3 Important components

- Two prompt versions one current and one proposed change.
- A clear measurable success metric defining what "better" actually means.
- A traffic split dividing real users between the two versions fairly.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Define a clear success metric to compare.
> - Split real traffic between prompt versions.
> - Collect results across enough real requests.
> - Roll out the version that genuinely performs better.

### 4.2 Internal processing

Internally the application hashes each user id together with an experiment name to get a stable number between 0 and 1. Users below the split point get version B and the rest get version A. Every request is logged with the variant name and prompt version. It also stores latency and cost and the outcome signal (thumbs up or task completed or escalated). When each variant reaches the planned sample size an analysis job counts successes per variant and runs a significance test. Only then does the team promote the winner.

![Defining a clear success metric splitting real traffic between prompt versions collecting results across enough real requests rolling out the genuinely better version](../images/a-b-testing-prompts/1785883227426-227709064.png)

*This flow is exactly the disciplined process behind confidently deciding a prompt change with real-world evidence.*

### 4.3 Data flow

Metrics commonly used in prompt A/B tests include user satisfaction or ratings task completion or conversion rate and escalation or error rate.

![Metrics commonly used in prompt A/B tests including user satisfaction or ratings task completion or conversion rate and escalation or error rate](../images/a-b-testing-prompts/1785883229151-106126605.png)

*Choosing among these metrics is exactly the practical decision behind defining what "better" genuinely means for a specific prompt change.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A production application serving real traffic splits that traffic randomly between two prompt versions. Real outcomes get tracked and compared between the groups and the better-performing version gets rolled out to all traffic.

![A production application serving real traffic traffic split between two prompt versions randomly real outcomes tracked and compared better-performing version rolled out to all traffic](../images/a-b-testing-prompts/1785883230822-575639689.png)

*This end-to-end view is exactly how A/B testing produces a confident evidence-based decision about a prompt change in a real production system.*

### 5.2 Component interaction

- The next lesson covers prompt debugging diagnosing why a prompt is not working as expected.
- This connects directly to prompt evaluation covered in an earlier category module extending offline testing into a live real-world comparison.
- It also connects to prompt versioning covered in an earlier category module tracking exactly which version served which portion of traffic.

### 5.3 Scalability considerations

A/B tests need enough traffic volume to reach statistically meaningful results making them more practical for high-traffic applications than very low-volume ones.

### 5.4 Where it fits in production

Production teams commonly A/B test significant system prompt changes before a full rollout especially for changes affecting core user experience.

---

## 6. Examples

### 6.1 Beginner example

Split traffic 50/50 between two summarization prompt versions and compare user thumbs up rates over a week. Before starting decide how many users you need. The smaller the improvement you want to detect the more users each variant needs.

### 6.2 Intermediate example

Run an A/B test on a support assistant's system prompt. The success metric is escalation rate and the guardrail metrics are customer satisfaction score and average response latency. The function below estimates users per variant for a two sided test at 5% significance and 80% power.

```python
from math import ceil, sqrt
from statistics import NormalDist


def users_per_variant(baseline_rate, expected_rate, alpha=0.05, power=0.8):
    z_alpha = NormalDist().inv_cdf(1 - alpha / 2)
    z_power = NormalDist().inv_cdf(power)
    average = (baseline_rate + expected_rate) / 2
    top = z_alpha * sqrt(2 * average * (1 - average))
    top += z_power * sqrt(baseline_rate * (1 - baseline_rate) + expected_rate * (1 - expected_rate))
    return ceil((top / (expected_rate - baseline_rate)) ** 2)


print("46% to 49%:", users_per_variant(0.46, 0.49), "users per variant")
print("46% to 56%:", users_per_variant(0.46, 0.56), "users per variant")
```

Output:

```text
46% to 49%: 4349 users per variant
46% to 56%: 392 users per variant
```

Detecting a three point gap needs about 4,349 users in each variant while a ten point gap needs only 392. This is why low traffic apps struggle to detect small prompt improvements.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A support platform A/B tests a proposed system prompt against its current version for two weeks. The new version cuts escalation rate from 18% to 15% with a p-value well below 0.05 and no rise in latency or complaints. Only then is it rolled out to all customers.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a runnable illustration of sticky traffic splitting and a two proportion z test that decides whether the difference between variants is real.

```python
import hashlib
from math import sqrt
from statistics import NormalDist


def assign_variant(user_id, experiment="summary-prompt-v2", share_b=0.5):
    key = f"{experiment}:{user_id}".encode()
    bucket = int(hashlib.sha256(key).hexdigest()[:8], 16) / 2**32
    return "B" if bucket < share_b else "A"


def compare_variants(success_a, total_a, success_b, total_b):
    rate_a = success_a / total_a
    rate_b = success_b / total_b
    pooled = (success_a + success_b) / (total_a + total_b)
    std_error = sqrt(pooled * (1 - pooled) * (1 / total_a + 1 / total_b))
    z = (rate_b - rate_a) / std_error
    p_value = 2 * (1 - NormalDist().cdf(abs(z)))
    return rate_a, rate_b, p_value


if __name__ == "__main__":
    print("user_42 gets", assign_variant("user_42"), "then", assign_variant("user_42"))

    split = [assign_variant(f"user_{i}") for i in range(10000)]
    print("Users in B:", split.count("B"), "of", len(split))

    for label, counts in [("Small test", (2, 4, 4, 4)), ("Full test", (1840, 4000, 1960, 4000))]:
        rate_a, rate_b, p_value = compare_variants(*counts)
        verdict = "ship B" if p_value < 0.05 and rate_b > rate_a else "keep A for now"
        print(f"{label}: A {rate_a:.1%} B {rate_b:.1%} p-value {p_value:.3f} -> {verdict}")
```

Output:

```text
user_42 gets A then A
Users in B: 5003 of 10000
Small test: A 50.0% B 100.0% p-value 0.102 -> keep A for now
Full test: A 46.0% B 49.0% p-value 0.007 -> ship B
```

### 7.2 Code explanation

- assign_variant hashes the experiment name and user id with SHA-256. The same user always gets the same variant even after a restart or on another server.
- Python's built in hash() is not used because string hashes are randomised per process. A user could switch variants after every deploy.
- Adding the experiment name to the key gives each experiment an independent split so the same users are not always in group B.
- compare_variants computes both success rates and a two sided p-value using a pooled two proportion z test from the standard library.
- The small test shows 50% against 100% with a p-value of 0.102 so it is not enough evidence. The full test shows 46% against 49% with a p-value of 0.007 so B is a real improvement.

### 7.3 Best coding practices

- Keep variant assignment consistent per user so nobody switches versions mid session.
- Decide the sample size before the test and do not stop the moment one variant looks ahead.
- Log the prompt version id with every request so results can be traced to exact prompt text.
- Change only one thing between A and B. If both the prompt and the model change you cannot tell which one caused the result.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Feature flag and experimentation platforms such as GrowthBook or Statsig or LaunchDarkly or Optimizely or Unleash manage traffic splits and sticky assignment.
- SciPy and statsmodels provide significance tests. statsmodels has proportions_ztest for comparing two success rates.

### 8.2 Frameworks

Prompt management tools covered in the prompt versioning lesson such as Langfuse can store several prompt versions under labels. Your application picks the label for each user's variant and traces record which version served each request.

### 8.3 Tools

Product analytics tools such as Amplitude or Mixpanel or PostHog track the success metrics per variant. LLM observability tools such as Langfuse or LangSmith add per variant latency and token cost and quality scores.

### 8.4 When to use each

Use A/B testing for significant prompt changes affecting core user experience especially on applications with enough traffic to reach meaningful results.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A/B testing provides the strongest possible evidence that a prompt change genuinely improves real-world outcomes.
- It catches discrepancies between offline evaluation results and actual real-world performance.

### 9.2 Drawbacks

- Low-traffic applications may take a long time to reach statistically meaningful results.
- Running an A/B test means some real users temporarily experience a version that might turn out to be worse.

### 9.3 Trade-offs

A/B testing trades some added complexity and time for the strongest possible confidence that a change genuinely helps in the real world.

### 9.4 Common mistakes

- Ending an A/B test too early before collecting enough data for a statistically meaningful result.
- Peeking at results every day and stopping as soon as p drops below 0.05. Repeated checking inflates false positives.
- Not defining a clear success metric upfront making it unclear what winning actually means.
- Judging the new prompt in its first few days only. Users may react to novelty and the effect can fade.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice A/B tests significant prompt changes before a full rollout especially for applications with meaningful real-world consequences.

### 10.2 Optimization techniques

Define the success metric and required sample size before starting the test avoiding the temptation to stop early based on partial results.

### 10.3 Performance recommendations

Monitor both the primary success metric and secondary safety or quality metrics together avoiding a change that wins on one measure but regresses on another.

---

## 11. Real Company Usage

### 11.1 Google

Google engineers published the paper Overlapping Experiment Infrastructure (KDD 2010) describing how Google runs many live experiments on the same traffic at once.

### 11.2 OpenAI

ChatGPT sometimes shows users two responses side by side and asks which one they prefer. This collects live preference feedback that helps compare model or prompt variants.

### 11.3 Meta

Facebook (now Meta) open sourced PlanOut a framework for defining online experiments and randomised assignment.

### 11.4 Netflix

Netflix has written publicly on its tech blog about its experimentation platform and runs A/B tests on most product changes.

### 11.5 Amazon

Amazon has publicly described Weblab its internal experimentation platform used to test changes on its website and services.

### 11.6 Microsoft

Microsoft runs its Experimentation Platform (ExP) across products such as Bing and Office. Researchers from it co wrote the book Trustworthy Online Controlled Experiments.

### 11.7 Production architecture

A typical production architecture routes a defined percentage of traffic to a new prompt version tracking results before deciding on a full rollout.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small A/B testing tool that splits simulated users between two prompt versions and compares their success rates.

### 12.2 Step-by-step implementation

1. Write two versions of a prompt for the same task.
2. Simulate assigning users consistently to one version or the other.
3. Simulate success outcomes for each variant.
4. Compare success rates and decide which version to roll out.

### 12.3 Production-ready approach

A production-ready approach defines clear success metrics upfront ensures sufficient sample size and monitors safety metrics alongside the primary comparison.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is inconsistent variant assignment. One frequent cause in Python is using hash(user_id) for bucketing. String hashes change every time the process restarts so users silently switch variants after each deploy.

### 13.2 Debugging techniques

When A/B test results look noisy or inconsistent verify that variant assignment is genuinely stable and consistent per user.

### 13.3 Monitoring

Monitor both variants continuously throughout the test watching for any unexpected safety or quality issues in either group.

### 13.4 Logging

Log which variant served each request along with the relevant outcome supporting accurate result analysis after the test.

### 13.5 Security

Ensure both prompt variants being tested still comply with the safety instructions covered in an earlier category module since an experimental version should not relax safety standards.

### 13.6 Cost optimization

A well-run A/B test avoids the larger cost of a full rollout of a prompt change that turns out to underperform in the real world.

---

## 14. Summary

### 14.1 Key takeaways

- A/B testing prompts compares two versions using real live traffic to determine which genuinely performs better.
- It provides stronger evidence than offline evaluation alone catching real-world discrepancies.
- A clear success metric and sufficient sample size are essential for a meaningful result.

### 14.2 Important points to remember

- Define a clear success metric before starting the test.
- Keep variant assignment consistent per user.
- The next lesson covers prompt debugging diagnosing why a prompt is not working as expected.

### 14.3 Quick revision

A/B testing prompts compares two versions using real live traffic providing the strongest evidence that a change genuinely improves real-world outcomes. The next lesson covers prompt debugging diagnosing why a prompt is not working as expected.

