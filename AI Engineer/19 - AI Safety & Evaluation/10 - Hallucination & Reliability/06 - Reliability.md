# Reliability

*AI Engineer › AI Safety & Evaluation › Hallucination & Reliability* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/reliability

Intrinsic and Extrinsic Hallucinations covered in the previous two lessons were specific error types in a single response. This lesson covers Reliability. It asks a bigger question: does the system get it right every time and not just some of the time?

![A model behaving consistently and trustworthily across many real interactions reliability being this broader quality of dependable behavior a model real users can genuinely depend on over time](../images/reliability/1785972671219-993963759.png)

*This is exactly what reliability captures: a model behaving consistently and trustworthily enough for real users to genuinely depend on it.*

---

## 1. Introduction

### 1.1 What is it?

Reliability is the probability that an AI system behaves correctly and consistently across repeated runs and varied inputs and over time. A model that answers a question right on 8 runs out of 10 is not reliable even though its average accuracy looks decent. The user who gets one of the 2 bad runs does not care about the average.

For LLM systems reliability has four parts. Consistency means the same request gets equally good answers on every run. Robustness means paraphrases and typos and Hindi English mixes do not break it. Faithfulness means it does not hallucinate. Operational reliability means timeouts and rate limits and outages are handled gracefully.

### 1.2 Why does it exist?

LLMs are probabilistic. Sampling with temperature above zero gives different outputs for the same input. Even at temperature zero providers do not guarantee identical outputs. Agents make it worse because one request becomes many steps and every step can fail. A 95 percent success rate per step gives only about 77 percent success across five steps.

Accuracy on a test set measures how good the system is on average. Reliability measures how often a user can count on it. Both are needed.

### 1.3 Why should you learn it?

Users and businesses adopt AI features they can depend on. A support bot that is right most of the time but occasionally invents a policy creates legal risk as Air Canada found in 2024. Knowing how to measure and improve reliability is what lets you ship an AI feature beyond a demo.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A reliable car is not judged by any single trip but by how consistently it starts runs and performs across many trips over years. Reliability judges a model the same way across many real interactions rather than any single response.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team tracking individual hallucination and accuracy metrics separately struggled to answer the simple question can users actually trust this model. Combining those metrics into an overall reliability score gave them that clear unified answer.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Intrinsic and Extrinsic Hallucinations covered in the previous two lessons are specific pieces. Reliability is needed as the umbrella concept tying every specific piece together into one overall answer about trustworthiness.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Reliability | How consistently a system behaves correctly across runs and inputs and time |
| pass@k | Chance that at least one of k attempts succeeds |
| pass^k | Chance that all k attempts succeed. Introduced as a reliability metric by the tau-bench agent benchmark |
| Flaky task | A task the system usually passes but fails on some runs |
| Robustness | Keeping quality when inputs are reworded or noisy |
| SLO | Service level objective. A target such as 99 percent of answers grounded or 99.5 percent of requests answered within 10 seconds |

### 3.2 Fundamental principles

Hallucination checks judge one response. Reliability judges the distribution of responses. Measure it by running each test case several times and looking at the worst runs and not only the average.

![Intrinsic and Extrinsic Hallucinations covered earlier being specific checkable error types compared with Reliability being the broader umbrella quality these specific errors all feed into](../images/reliability/1785972673334-632298736.png)

*This comparison shows exactly how reliability sits above the specific checks covered in the previous two lessons.*

pass@k is optimistic: it asks whether the system can succeed. pass^k is pessimistic: it asks whether it succeeds every time. A gap between them is the signature of an unreliable system.

### 3.3 Important components

- Consistency: equally good answers across repeated runs of the same input.
- Robustness: stable quality across paraphrases and noisy inputs.
- Faithfulness: answers stay grounded in the given sources.
- Operational resilience: timeouts and retries and fallbacks when a provider fails.
- Graceful failure: saying it does not know instead of guessing.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Build a test set of real tasks with clear pass or fail checks.
> - Run every task several times. Five to ten runs is common.
> - Add paraphrased and noisy versions of key tasks.
> - Compute success rate and pass^k per task and per category.
> - Investigate flaky tasks first. Then set SLOs and keep tracking them in production.

### 4.2 Internal processing

Each run produces a pass or fail per task. Aggregating by task shows which tasks are flaky. Aggregating by category such as refunds or address changes shows where to focus prompt or retrieval or tool fixes.

![Many real interactions accumulate over time across a deployed model consistency accuracy and trustworthiness getting tracked across all of them checking if the model behaves dependably across this broad range of real usage a reliable model real users can genuinely trust and depend on if yes an unreliable model needing deeper investigation and improvement if no](../images/reliability/1785972674938-791790555.png)

*This flow is exactly the practical process behind assessing a model's overall reliability across many real interactions.*

### 4.3 Data flow

In production the same idea uses live signals: grounding check results and user thumbs down and escalations and tool errors and timeouts. They roll up into reliability metrics per feature. A single top level number is fine for leadership but engineers must always be able to drill into the parts.

![Why reliability matters as the umbrella goal of this entire module including tying together every specific quality covered so far into one overall goal giving a single measure of whether users can genuinely trust a model and connecting directly to every later lesson in this module from Grounded Generation onward](../images/reliability/1785972676752-973120877.png)

*Recognizing these benefits together is exactly why reliability serves as the organizing concept for the rest of this module.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Specific quality checks such as hallucination rate and consistency and accuracy feed one reliability view. A drop in that view triggers an investigation into the specific category behind it. Fixes to that category raise overall reliability.

![Every specific quality check feeding into an overall reliability assessment hallucination rates consistency and accuracy combining into one reliability picture a low overall reliability score triggering deeper investigation across specific categories improvements to specific categories raising the model's overall reliability](../images/reliability/1785972678379-823651657.png)

*This end-to-end view is exactly how reliability functions as the combined overall picture drawn from many specific quality checks.*

### 5.2 Component interaction

- Output Stability and Robustness Testing covered earlier in Module 6 Prompt Evaluation measure two parts of reliability.
- Intrinsic and Extrinsic Hallucination checks from the previous two lessons supply the faithfulness signal.
- The next lesson covers Grounded Generation which makes answers more reliable by anchoring them to sources.
- Confidence Scoring and Calibration and Fallback Strategies later in this module decide what to do when the system may be wrong.

### 5.3 Scalability considerations

Running every test case several times multiplies evaluation cost. Run the full repeated suite before releases and a smaller repeated sample nightly. In production you get repetition for free because many users ask similar questions.

### 5.4 Where it fits in production

Reliability is tracked as SLOs on dashboards next to latency and cost. Release gates check pass^k on a fixed test set so a new prompt or model cannot ship if it makes key tasks flaky.

---

## 6. Examples

### 6.1 Beginner example

Ask your assistant "What is the refund window for annual plans?" ten times. If it says 30 days nine times and 14 days once your accuracy is 90 percent. Your reliability for that question is poor because one user in ten gets a wrong policy. Lowering temperature and grounding the answer in the policy document are the first fixes.

### 6.2 Intermediate example

Operational reliability is the part most tutorials skip. The OpenAI Python SDK lets you set a timeout and automatic retries on the client. Catch the specific errors so users get a clear message instead of a crash. This sketch needs an API key.

```python
import openai
from openai import OpenAI

client = OpenAI(timeout=20.0, max_retries=3)


def ask(question):
    try:
        response = client.responses.create(model="gpt-5-mini", input=question)
        return response.output_text
    except openai.APITimeoutError:
        return "The assistant is slow right now. Please try again in a minute."
    except openai.RateLimitError:
        return "We are getting a lot of requests. Please try again shortly."
    except openai.APIConnectionError:
        return "Could not reach the assistant. Please check back soon."
```

The SDK already retries some failures such as rate limits and server errors with backoff. max_retries controls how many times. Fallback Strategies later in this module covers switching to a backup model instead of only returning a message.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> An e-commerce support agent passed 90 percent of its test tasks in a single run. When the team ran each task 8 times they found address changes failed on almost half the runs because the agent sometimes skipped the confirmation tool call. Fixing the tool description and adding a check for the confirmation step raised pass^4 on that category far more than any prompt tweak to the overall bot.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a runnable reliability report. Each task was run 8 times and 1 means the run passed. The code computes the success rate and pass@4 and pass^4 per task and finds flaky tasks.

```python
from math import comb

runs = {
    "refund-policy":   [1, 1, 1, 1, 1, 1, 1, 1],
    "order-status":    [1, 1, 1, 0, 1, 1, 1, 1],
    "address-change":  [1, 0, 1, 0, 1, 1, 0, 1],
    "gst-invoice":     [0, 0, 1, 0, 0, 1, 0, 0],
    "cancel-order":    [1, 1, 1, 1, 1, 1, 1, 0],
}


def pass_at_k(n, c, k):
    if n - c < k:
        return 1.0
    return 1 - comb(n - c, k) / comb(n, k)


def pass_hat_k(n, c, k):
    return comb(c, k) / comb(n, k)


def report(runs, k):
    rows = []
    for task, results in runs.items():
        n, c = len(results), sum(results)
        rows.append((task, c / n, pass_at_k(n, c, k), pass_hat_k(n, c, k)))
    return rows


if __name__ == "__main__":
    k = 4
    rows = report(runs, k)
    print(f"{'task':<15}{'success':>8}{'pass@4':>8}{'pass^4':>8}")
    for task, rate, at_k, hat_k in rows:
        print(f"{task:<15}{rate:>8.2f}{at_k:>8.2f}{hat_k:>8.2f}")
    mean = lambda i: sum(r[i] for r in rows) / len(rows)
    print(f"{'average':<15}{mean(1):>8.2f}{mean(2):>8.2f}{mean(3):>8.2f}")
    flaky = [t for t, rate, _, hat in rows if rate >= 0.5 and hat < 0.5]
    print("flaky tasks:", flaky)
```

Output:

```text
task            success  pass@4  pass^4
refund-policy      1.00    1.00    1.00
order-status       0.88    1.00    0.50
address-change     0.62    1.00    0.07
gst-invoice        0.25    0.79    0.00
cancel-order       0.88    1.00    0.50
average            0.72    0.96    0.41
flaky tasks: ['address-change']
```

### 7.2 Code explanation

- pass_at_k uses the unbiased estimator 1 minus C(n minus c, k) over C(n, k) where n is runs and c is passes.
- pass_hat_k is C(c, k) over C(n, k): the chance that k runs picked from the n all passed.
- The averages tell the story. pass@4 is 0.96 so the system can do almost everything. pass^4 is 0.41 so it does it every time for well under half the tasks.
- A flaky task here is one that passes at least half the time but rarely passes 4 runs in a row. address-change is the one to fix first. gst-invoice fails mostly so it is a capability gap and not flakiness.

### 7.3 Best coding practices

- Run each test case several times and store every run and not just the average.
- Report reliability per task and per category alongside any combined score.
- Fix the seed and model version and prompt version for every evaluation run so results are comparable.
- Set timeouts and retries on every model call and catch specific errors.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- tau-bench: an agent benchmark from Sierra that introduced pass^k to measure consistency across repeated trials.
- HELM from Stanford: a holistic evaluation framework that reports robustness and calibration next to accuracy.
- Promptfoo and DeepEval: evaluation tools that can repeat test cases and run assertions in CI.

### 8.2 Frameworks

Continuous Evaluation covered earlier tracks reliability trends over time as the model and its usage change. Observability tools such as LangSmith and Langfuse store traces so you can see which step failed on a flaky run.

### 8.3 Tools

Provider SDK options such as timeout and max_retries handle transient failures. Grounding checks from the previous two lessons and Confidence Scoring covered later add per response signals you can roll into reliability metrics.

### 8.4 When to use each

Use specific checks like hallucination detection to find and fix individual errors. Use repeated runs and pass^k to measure whether the system is dependable. Use SLOs and dashboards to keep it dependable after launch.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Shows the failures that a single run average hides.
- Points engineering effort at flaky tasks where users actually get hurt.
- Gives a clear release gate that product and engineering can agree on.

### 9.2 Drawbacks

- Repeated runs multiply evaluation cost and time.
- A single combined reliability score can hide which category is failing.
- Pass or fail checks for open ended answers need careful design or an LLM judge.

### 9.3 Trade-offs

Lower temperature and stricter prompts improve consistency but can make answers rigid. More checks and retries improve reliability but add latency and cost. Decide per feature: a refund policy answer needs consistency more than creativity.

### 9.4 Common mistakes

- Evaluating each test case once and calling the average reliability.
- Reporting pass@k for a customer facing feature where pass^k is what users experience.
- Tracking only the combined score and losing sight of which category is failing.
- Ignoring operational failures such as timeouts which users see as unreliability too.

---

## 10. Best Practices

### 10.1 Industry standards

Mature teams run repeated evaluations before each release and track reliability SLOs in production. Agent benchmarks now commonly report consistency over multiple trials and not just single run success.

### 10.2 Optimization techniques

Ground answers in sources and lower temperature for factual tasks. Use structured outputs to remove format failures. Add validation and a retry for tool calls that fail checks. Each of these usually improves pass^k more than switching to a bigger model.

### 10.3 Performance recommendations

Whenever overall reliability drops break it down by category and task and step straight away. The fix is almost always local to one part of the system.

---

## 11. Real Company Usage

### 11.1 Air Canada chatbot ruling

In 2024 a Canadian tribunal held Air Canada responsible after its website chatbot gave a customer wrong information about bereavement fares. The airline argued the chatbot was responsible for its own words. The tribunal rejected that argument. One unreliable answer became a legal liability for the company.

### 11.2 Sierra tau-bench

Sierra published tau-bench in 2024 to test customer service agents on retail and airline tasks. It introduced pass^k and showed that agents which succeed on a task once often fail when the same task is repeated. This made consistency across runs a standard part of agent evaluation.

### 11.3 Google AI Overviews

Soon after Google launched AI Overviews in Search in 2024 users shared odd answers such as a suggestion to add glue to pizza sauce. Google published a post explaining the causes and the fixes it made including better handling of nonsensical queries and less reliance on satire and forum content. Rare failures at huge scale still reach many people.

### 11.4 Stanford HELM

Stanford's HELM benchmark evaluates language models on many scenarios and reports metrics such as robustness and calibration next to accuracy. It is a public example of treating reliability as more than one accuracy number.

### 11.5 Provider status pages

Major model providers publish public status pages with incident history. Production teams subscribe to them and design timeouts and retries and backup models because provider outages do happen.

### 11.6 Reliability SLOs

Teams that run AI features in production commonly set SLOs such as a target grounded answer rate and a latency target and they track error budgets against them. This applies standard site reliability practice to AI quality.

### 11.7 Production architecture

A typical setup logs every request with its trace and grounding result and user feedback. Nightly jobs rerun a fixed test set several times. Dashboards show SLOs per feature with drill downs and alerts fire when a metric breaches its target.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a reliability report for a small assistant using the code in 7.1 as the scoring core.

### 12.2 Step-by-step implementation

1. Write 10 test questions with a clear pass rule each such as the answer must contain 30 days.
2. Run each question 8 times against your assistant and save every answer.
3. Score each run and feed the results into the code from 7.1.
4. Find the flakiest task and change one thing such as temperature or grounding or the prompt.
5. Rerun and compare pass^4 before and after.

### 12.3 Production-ready approach

A production-ready approach keeps a versioned test set. It runs repeated evaluations in CI and blocks releases that lower pass^k on key tasks. It tracks SLOs per feature with drill down to every underlying metric.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is caching model responses during evaluation so repeated runs return the same answer and the system looks perfectly consistent. Another is a pass rule so loose that wrong answers pass.

### 13.2 Debugging techniques

For a flaky task put a passing run and a failing run side by side with their full traces. The first point where they diverge such as a different retrieved chunk or a skipped tool call is usually the root cause.

### 13.3 Monitoring

Monitor reliability SLOs and their parts together: grounding failure rate and tool error rate and timeout rate and escalation rate. Alert on trends and not just single spikes.

### 13.4 Logging

Log the model version and prompt version and retrieved context and tool calls for every request. Without these you cannot explain why one run failed and the next passed.

### 13.5 Security

Adversarial inputs are a reliability problem too. A jailbreak or prompt injection that works one time in twenty still works. Include attack prompts from Module 9 in your repeated runs and track their success rate like any other task.

### 13.6 Cost optimization

Repeated evaluation costs money but a flaky feature costs more in support tickets and refunds and lost trust. Save cost by repeating only key and recently changed tasks on every build and the full suite before releases.

---

## 14. Summary

### 14.1 Key takeaways

- Reliability is about correct behaviour every time and not just on average.
- Measure it with repeated runs and pass^k next to pass@k.
- It covers consistency and robustness and faithfulness and operational resilience.

### 14.2 Important points to remember

- Always keep the per task and per category breakdown next to any combined score.
- Handle timeouts and rate limits in code because users see them as unreliability.
- The next lesson covers Grounded Generation which anchors answers to verified sources while they are written.

### 14.3 Quick revision

Reliability means the system behaves correctly across repeated runs and varied inputs and over time. Measure it with repeated evaluations and pass^k and keep the breakdown by task. The next lesson covers Grounded Generation which anchors answers to verified sources while they are written.

