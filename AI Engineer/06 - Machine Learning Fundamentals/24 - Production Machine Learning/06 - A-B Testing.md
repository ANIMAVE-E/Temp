# A/B Testing

*AI Engineer › Machine Learning Fundamentals › Production Machine Learning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/a-b-testing

The previous lesson covered the model registry which records which model version is the production champion. A/B Testing covers how to prove on real live traffic that a challenger version actually deserves to replace it.

![Live traffic split so half sees model A and half sees model B](../images/a-b-testing/1785842639908-646923291.png)

*This is exactly what A/B testing does: it compares two model versions using real traffic split between them.*

---

## 1. Introduction

### 1.1 What is it?

A/B testing is a randomised controlled experiment on live traffic. Users are randomly split into a control group (A) that keeps the current production model and a treatment group (B) that gets the challenger. After enough users have passed through both groups the team compares a business metric such as conversion rate or orders per user and uses a statistical test to decide whether the difference is real.

### 1.2 Why does it exist?

A model that wins on offline validation metrics does not always win with real users. Offline data cannot show how people react to new recommendations or how a new ranking changes what they click next. A/B testing exists to measure the real effect directly. Random assignment is the key. Because the only systematic difference between the groups is the model any difference in outcomes can be credited to the model.

### 1.3 Why should you learn it?

A/B testing is the standard way to decide whether a new model should replace the production version. It combines the hypothesis testing and p-values you met in the Statistics module of the Statistics and Probability course with the engineering of routing live traffic.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A restaurant testing a new biryani recipe serves it to a random half of its customers for two weeks while the other half get the old recipe. It then compares how many customers reorder. Random choice matters. If the new recipe went only to weekend customers the result would mix up the recipe effect with the weekend effect. A/B testing brings this same fair comparison to model deployment.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A shopping app's new recommendation model improves offline recall by 4 percent. The team wants proof that it actually increases orders per user before replacing the current model. They also want to be sure it does not hurt page load time or increase returns.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without A/B testing a team ships models based only on offline metrics. Some of those models quietly hurt revenue or user experience in ways offline validation could not predict.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Control group | Users who keep the current production model (A) |
| Treatment group | Users who get the new challenger model (B) |
| Randomisation unit | What gets assigned to a group. Usually the user so one person always sees the same model |
| Primary metric | The one business metric the decision is based on such as conversion rate |
| Guardrail metric | A metric that must not get worse such as latency or complaints or returns |
| Statistical significance | Evidence that the observed difference is unlikely to be random chance. Usually p below 0.05 |
| Minimum detectable effect | The smallest real improvement the test is designed to detect |
| Power | The chance the test detects a real effect of that size. Usually set to 80 percent |
| Sample ratio mismatch | When the groups' sizes differ from the planned split more than chance allows. A sign of a bug |

### 3.2 Fundamental principles

A/B testing randomly splits live traffic between a control group on the current model and a treatment group on the challenger. The sample size is fixed in advance from the minimum effect worth detecting. When the planned sample is reached the primary metric is compared with a statistical test and guardrail metrics are checked before any decision.

![Incoming live traffic splitting into group A seeing the current production model and group B seeing the new candidate model](../images/a-b-testing/1785755428718-673055842.png)

*This random traffic split is what allows a fair unbiased comparison between the two models.*

### 3.3 Important components

- Random and consistent assignment of each user to control or treatment.
- Logging of every assignment and every outcome.
- A primary metric plus guardrail metrics decided before the test starts.
- A planned sample size and a statistical analysis at the end.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Write down the hypothesis and the primary metric and the guardrails and the minimum detectable effect.
> - Calculate the sample size needed per group and estimate how many days that takes.
> - Assign users randomly and consistently and serve the champion to control and the challenger to treatment.
> - When the planned sample is reached check the split ratio and then test the primary metric and the guardrails and decide.

### 4.2 Internal processing

Assignment is usually done by hashing the user ID together with the experiment name into a bucket number. The same user always lands in the same bucket so they never flip between models. Different experiments use different names so their splits are independent. The service then routes the request to the right model version and logs the user and group and outcome.

For a conversion metric the analysis is a two-proportion z-test which compares two rates. Report a confidence interval for the difference and not only a p-value because the interval also shows how big the effect might be. Before trusting any result check for a sample ratio mismatch. If a 50 50 split produced groups of very different sizes something is broken such as a bot filter or a crash that affects only one model.

### 4.3 Data flow

Live requests pass through the assignment step into the control or treatment model. Assignments and outcomes such as clicks and orders are logged and joined later in an analysis job that computes the metrics and the tests.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Offline metrics may look promising during development. Real users interacting with the model reveal the true business impact.

![Offline metrics looking promising real users revealing the true business impact and only live traffic telling the full story](../images/a-b-testing/1785755430190-578581292.png)

*This gap between offline metrics and real-world impact is exactly why A/B testing remains essential even after thorough offline validation.*

### 5.2 Component interaction

- A/B testing compares a challenger version with the champion recorded in the model registry from the previous lesson.
- It applies hypothesis testing and p-values and confidence intervals from the Statistics module of the Statistics and Probability course.
- CI/CD for ML covered next automates shipping the winning model once a test concludes.

### 5.3 Scalability considerations

At high traffic the assignment must be fast and stateless which is why hashing is used instead of a database lookup. Large companies run many experiments at once on the same users. They rely on independent hashing per experiment or on separate layers so tests do not interfere.

### 5.4 Where it fits in production

A/B testing is usually the last gate before a new model fully replaces production. Teams often run a shadow test first (the challenger scores live traffic but its output is not shown) and a small canary rollout to catch crashes and latency problems before the real A/B test.

---

## 6. Examples

### 6.1 Beginner example

Assign users to groups with a hash. The split is close to 50 50 and a user always gets the same group. The same user can land in different groups for different experiments.

```python
import hashlib
from collections import Counter


def assign(user_id, experiment, treatment_share=0.5):
    key = f"{experiment}:{user_id}".encode()
    bucket = int(hashlib.sha256(key).hexdigest(), 16) % 10_000
    return "treatment" if bucket < treatment_share * 10_000 else "control"


counts = Counter(assign(f"user{i}", "ranker_v2") for i in range(100_000))
print(counts)
print("user42 on 5 visits:", {assign("user42", "ranker_v2") for _ in range(5)})
for user in ["user1", "user2", "user3", "user4"]:
    print(user, assign(user, "ranker_v2"), assign(user, "search_v3"))
```

```text
Counter({'treatment': 50104, 'control': 49896})
user42 on 5 visits: {'control'}
user1 control treatment
user2 treatment control
user3 treatment control
user4 control control
```

### 6.2 Intermediate example

Plan the sample size before starting. With a 5 percent baseline conversion rate this computes how many users each group needs to detect different lifts with 80 percent power at a 5 percent significance level.

```python
from math import ceil

from statsmodels.stats.power import NormalIndPower
from statsmodels.stats.proportion import proportion_effectsize

baseline = 0.050
for target in [0.060, 0.055, 0.0525]:
    effect = proportion_effectsize(target, baseline)
    n = NormalIndPower().solve_power(effect_size=effect, alpha=0.05, power=0.8, ratio=1.0)
    lift = (target - baseline) / baseline
    print(f"detect {baseline:.2%} -> {target:.2%} (lift {lift:.0%}): {ceil(n):,} users per group")
```

```text
detect 5.00% -> 6.00% (lift 20%): 8,143 users per group
detect 5.00% -> 5.50% (lift 10%): 31,218 users per group
detect 5.00% -> 5.25% (lift 5%): 122,107 users per group
```

Halving the effect you want to detect roughly quadruples the users you need. This is why small apps struggle to detect small improvements and why the minimum detectable effect must be chosen before the test.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A streaming platform tests a new ranking model for its home page. Members are split by a hash of their account ID. The primary metric is viewing hours per member and the guardrails are playback start time and cancellation rate. The test runs for the planned two weeks so that both weekdays and weekends are covered. The new model ships only if viewing hours improve and no guardrail gets worse.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete analysis of a finished test that was planned for 31 thousand users per group (enough for a 10 percent lift). It checks the sample ratio and then runs a two-proportion z-test and reports a confidence interval and a decision.

```python
import numpy as np
from scipy.stats import chisquare
from statsmodels.stats.proportion import confint_proportions_2indep, proportions_ztest

rng = np.random.default_rng(11)
n_control, n_treatment = 31_400, 31_550
conv_control = rng.binomial(n_control, 0.050)
conv_treatment = rng.binomial(n_treatment, 0.056)

srm_p = chisquare([n_control, n_treatment]).pvalue
print(f"sample ratio check p={srm_p:.3f}", "OK" if srm_p > 0.001 else "MISMATCH: stop and debug")

rate_c, rate_t = conv_control / n_control, conv_treatment / n_treatment
z, p_value = proportions_ztest([conv_treatment, conv_control], [n_treatment, n_control])
low, high = confint_proportions_2indep(conv_treatment, n_treatment, conv_control, n_control)

print(f"control {rate_c:.4f}  treatment {rate_t:.4f}  relative lift {(rate_t - rate_c) / rate_c:+.1%}")
print(f"z={z:.2f} p={p_value:.4f}")
print(f"95% CI for difference: [{low:+.4f}, {high:+.4f}]")
print("decision:", "ship treatment" if p_value < 0.05 and low > 0 else "keep control")
```

```text
sample ratio check p=0.550 OK
control 0.0492  treatment 0.0581  relative lift +18.2%
z=4.97 p=0.0000
95% CI for difference: [+0.0054, +0.0124]
decision: ship treatment
```

### 7.2 Code explanation

- chisquare tests whether 31400 versus 31550 users is a plausible result of a 50 50 split. p=0.550 means yes. A tiny p-value here would mean the experiment is broken and the result cannot be trusted.
- proportions_ztest compares the two conversion rates. It is the right test for yes or no outcomes. A test on only a handful of users per group would be far too small to say anything.
- confint_proportions_2indep gives a 95 percent interval for the difference in rates. The whole interval is above zero so the improvement is very likely real and is between about 0.5 and 1.2 percentage points.
- Real decisions also check the guardrail metrics in the same way before shipping.

### 7.3 Best coding practices

- Fix the sample size and the duration in advance and analyse once at the end.
- Run for at least one full week so weekday and weekend behaviour are both included.
- Pick one primary metric that reflects the real goal and a few guardrails.
- Always check for sample ratio mismatch before reading results.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scipy and statsmodels for z-tests and t-tests and power calculations and confidence intervals.
- Open source experimentation platforms such as GrowthBook that handle assignment and analysis.
- Commercial experimentation and feature flag platforms such as Optimizely and Statsig and LaunchDarkly.

### 8.2 Frameworks

Large companies build internal experimentation platforms that handle assignment and metric pipelines and automated analysis so every team runs tests the same way.

### 8.3 Tools

Feature flag tools control which users see which model version and let teams stop a test instantly if a guardrail breaks.

### 8.4 When to use each

Use a classic A/B test when you need a clear and trustworthy decision between two models. Consider interleaving for ranking models (both models' results are mixed in one list) when traffic is limited. Consider multi-armed bandits when you care more about earning during the test than about a precise measurement.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Measures the real business effect of a model on real users.
- Random assignment makes the comparison fair.
- Catches models that look good offline but hurt users.

### 9.2 Drawbacks

- Some users are exposed to a possibly worse model during the test.
- Needs a large sample to detect small effects which can take weeks.
- Short tests can be fooled by novelty effects where users react to anything new.

### 9.3 Trade-offs

A/B testing gives trustworthy real-world evidence. It trades away speed because the test must run its planned length and needs enough users.

### 9.4 Common mistakes

- Peeking at the p-value every day and stopping the first time it drops below 0.05. This greatly inflates false positives as the simulation in 13.1 shows.
- Randomising by request instead of by user so the same person sees both models.
- Choosing a metric that is easy to move but does not reflect the real goal.
- Ignoring a sample ratio mismatch.

---

## 10. Best Practices

### 10.1 Industry standards

Write down the hypothesis and metrics and sample size before the test starts and analyse once at the planned end.

### 10.2 Optimization techniques

Calculate the required sample size in advance from the baseline rate and the minimum effect worth detecting.

### 10.3 Performance recommendations

Use guardrail metrics such as latency and error rate so a model that wins on clicks but slows the app is not shipped.

---

## 11. Real Company Usage

### 11.1 Microsoft Bing

Ron Kohavi and Stefan Thomke wrote in Harvard Business Review (2017) about a Bing test of a small change to how ad headlines were shown. It raised revenue by 12 percent and was worth over 100 million dollars a year in the US.

### 11.2 Booking.com

Booking.com is known for running more than a thousand experiments at the same time and lets any team test changes on live traffic.

### 11.3 Netflix

The Netflix tech blog describes how product changes including recommendation algorithms and artwork choices are tested with A/B tests on members before rollout.

### 11.4 Google

Google famously tested 41 shades of blue for its link colour in 2009. It runs thousands of experiments on search every year.

### 11.5 LinkedIn

LinkedIn has published papers on its experimentation platform that runs thousands of concurrent experiments and on challenges such as network effects between users.

### 11.6 Airbnb

Airbnb has written about its Experiment Reporting Framework and lessons from running experiments on a two-sided marketplace of hosts and guests.

### 11.7 Production architecture

A typical setup has a hashing-based assignment service and a feature flag that picks the model version and logs every assignment. A metrics pipeline joins assignments with outcomes and an analysis job computes results with sample ratio checks and confidence intervals at the planned end of the test.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Plan and simulate and analyse an A/B test that compares two model versions.

### 12.2 Step-by-step implementation

1. Choose a baseline conversion rate and a minimum detectable effect and compute the sample size per group.
2. Assign simulated users with a hash and simulate outcomes for control and treatment.
3. Check the sample ratio and run a two-proportion z-test with a confidence interval.
4. Simulate an A/A test with daily peeking and measure how often it falsely declares a winner.

### 12.3 Production-ready approach

A production-ready approach plans the sample size and duration in advance and uses consistent user-level assignment. It checks guardrails and sample ratio and analyses once at the planned end. Teams that need to look early use sequential testing methods that are designed for repeated looks.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common and serious mistake is peeking. If you check the p-value every day and stop as soon as it is below 0.05 you will often declare a winner when there is no real difference. This simulation runs 2000 A/A tests where both groups are identical.

```python
import numpy as np
from scipy.stats import norm

rng = np.random.default_rng(5)
n_tests, days, users_per_day, rate = 2000, 20, 500, 0.05

a = rng.binomial(users_per_day, rate, size=(n_tests, days)).cumsum(axis=1)
b = rng.binomial(users_per_day, rate, size=(n_tests, days)).cumsum(axis=1)
n = users_per_day * np.arange(1, days + 1)

pooled = (a + b) / (2 * n)
se = np.sqrt(pooled * (1 - pooled) * 2 / n)
p_values = 2 * norm.sf(np.abs((b - a) / n / se))

print(f"false positives checking once at the end: {np.mean(p_values[:, -1] < 0.05):.1%}")
print(f"false positives stopping at first p<0.05:  {np.mean((p_values < 0.05).any(axis=1)):.1%}")
```

```text
false positives checking once at the end: 5.1%
false positives stopping at first p<0.05:  25.6%
```

Checking once gives the expected 5 percent false alarm rate. Stopping at the first significant day raises it to about 26 percent. So never stop a test early just because it looks significant. Equally do not keep extending a test until it becomes significant.

### 13.2 Debugging techniques

If results look strange first check the sample ratio and the assignment logs. Then check that both groups were logged the same way and that the treatment model did not fail more often and fall back to the control model.

### 13.3 Monitoring

Monitor guardrail metrics daily during the test so a broken model can be stopped quickly. Stopping for harm is fine. Stopping early for a win is not.

### 13.4 Logging

Log every assignment with the experiment name and user ID and model version and timestamp so the analysis can be audited and rerun.

### 13.5 Security

Keep the hashing salt and experiment configuration under access control so nobody can steer specific users into a group. Make sure tests on sensitive decisions such as credit or pricing go through legal and fairness review.

### 13.6 Cost optimization

Run tests for the planned duration and no longer. Use the sample size calculation to avoid tests that are too small to detect anything useful and waste traffic.

---

## 14. Summary

### 14.1 Key takeaways

- A/B testing compares a challenger model with the champion on randomly split live traffic.
- Plan the metric and sample size first and analyse once at the end.
- Check sample ratio and guardrails and report a confidence interval.

### 14.2 Important points to remember

- Calculate the sample size before running a test.
- Choose a primary metric that really matters and a few guardrails.
- Never stop a test early because it looks significant. Peeking inflates false positives.

### 14.3 Quick revision

A/B testing proves on real users whether a challenger model improves business outcomes before it replaces the champion. The next lesson covers CI/CD for ML which automates shipping a proven winning model safely.

