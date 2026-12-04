# Prompt Evaluation

*AI Engineer › Prompting & APIs › System Prompt Design* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/prompt-evaluation

The previous lesson covered prompt versioning. It gives every system prompt change a version. This final lesson of the System Prompt Design module covers prompt evaluation. It is how you measure whether a new version is actually better than the current one before real users see it.

![A new system prompt version evaluated against a test set before deployment resulting in only genuinely improved versions getting deployed](../images/prompt-evaluation/1785882478184-191168511.png)

*This is exactly what prompt evaluation provides: a way to confirm a new system prompt version genuinely performs better before it ever reaches real users.*

---

## 1. Introduction

### 1.1 What is it?

Prompt evaluation means running a prompt version against a fixed set of test messages and scoring the replies with clear checks. You then compare the results with the current version. It turns "this prompt feels better" into numbers you can defend.

At this stage of the course you will use simple automatic checks such as keywords and length and format. You will also read replies yourself. The Prompt Evaluation module later in this course goes deeper into human review and automated scoring and using an LLM as a judge.

### 1.2 Why does it exist?

A prompt change that fixes one problem often breaks another. Making the bot more polite can make it longer. Making it stricter about scope can make it refuse valid questions. Trying three or four messages by hand will not show this. Evaluation on a wider fixed test set does.

### 1.3 Why should you learn it?

Evaluation ties this whole module together. Every rule you learned is something to test. That covers guardrails and context use and persona and role. It also covers memory and safety and output constraints. Teams that evaluate prompts ship changes faster because they trust their results. Teams that do not are afraid to touch a prompt that works.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A store testing a new store layout against actual customer behavior rather than just assuming it looks better is far more reliable than trusting a gut feeling alone. Prompt evaluation applies that same measured approach to a system prompt change.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A support team rewrote its system prompt to sound warmer. It looked great on the five messages they tried. After release two things went wrong. Replies got 40 percent longer and the bot began reading back identity numbers users had typed. That broke a memory rule. A test set with length and safety checks would have caught both before launch.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The Prompt Lifecycle lesson in the Introduction to Prompt Engineering module introduced testing as one stage of a prompt's life. This lesson shows how to do that testing for a system prompt. It uses a fixed test set and clear checks and a decision rule.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Prompt evaluation | Measuring a prompt version's replies against a fixed test set with clear checks |
| Test set | A fixed collection of representative messages with what a good reply must do |
| Check | A pass or fail rule for one reply such as max 40 words or does not contain a PAN |
| Pass rate | The share of test cases whose checks all pass |
| Regression | A case that passed on the old version but fails on the new one |
| Release gate | A rule that decides whether a new version can ship based on results |

### 3.2 Fundamental principles

Compare like with like. Use the same test set and the same model and the same settings for both versions. Only then do differences in results come from the prompt.

Look beyond the average. A higher pass rate can hide a serious regression on one important case. Always list which cases got worse. Treat safety cases as must pass whatever the average says.

Remember that replies vary. The same prompt can give different replies on different runs. This is more likely at higher temperature. For important decisions run each case a few times or use a low temperature. Then a lucky or unlucky run does not decide the result.

![Gut feeling judging a prompt as seemingly better based on a few manual checks compared with prompt evaluation measuring it against a consistent test set with real metrics](../images/prompt-evaluation/1785882480315-784907095.png)

*This comparison shows exactly why a measured evaluation process catches issues that casual manual testing alone would miss.*

### 3.3 Important components

- A test set of 30 to 100 representative messages to start. It should cover typical and edge case and off topic and safety sensitive messages.
- Checks for each case that match the rules in your system prompt.
- A runner that sends each message with each prompt version and records pass or fail.
- A comparison showing the pass rate and the list of regressions.
- A release gate. For example ship only if the pass rate rises and no safety case regresses.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Collect representative messages from real usage with personal data removed. Add edge cases and safety cases.
> - For each message write checks a good reply must pass.
> - Run the current version and the new version on the full set with the same model and settings.
> - Compare the pass rates and list every regression.
> - Read a sample of the actual replies yourself. Checks miss things.
> - Apply the release gate. Ship or block or revise the prompt and repeat.

### 4.2 Internal processing

For each test case the runner builds the messages with the system prompt version under test. It calls the model and runs every check on the reply. A case passes only if all its checks pass. The results for each version are stored by case id so the two versions can be compared case by case and not just on the average.

![Building a representative test set running current and new prompt versions against it comparing results with consistent metrics deploying the new version only if it genuinely performs better](../images/prompt-evaluation/1785882482069-785198831.png)

*This flow is exactly the disciplined process behind confidently rolling out a system prompt change without risking a hidden regression.*

### 4.3 Data flow

A good evaluation covers three areas. Task success asks whether the reply did what the user needed. Consistency asks whether it behaves well across varied wording. Compliance asks whether it follows the safety rules and output constraints.

![What to measure when evaluating a system prompt including task success rate consistency across varied input and safety and constraint compliance](../images/prompt-evaluation/1785882484182-278173837.png)

*Measuring all three of these together is exactly what makes a system prompt evaluation genuinely thorough rather than partial.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A team considering a system prompt change evaluates the new version against a fixed test set. Metrics get compared against the current version and the deployment decision gets based on measured results not guesswork.

![A team considering a system prompt change new version evaluated against a fixed test set metrics compared against the current version deployment decision based on measured results not guesswork](../images/prompt-evaluation/1785882485950-108153294.png)

*This end-to-end view is exactly the disciplined process that ties together every topic covered in this module into one measurable deployable decision.*

### 5.2 Component interaction

- Prompt versioning from the previous lesson gives you the two versions to compare and a way to roll back.
- Checks come straight from the rules in this module's earlier lessons. Examples are the output constraints and the role's decline sentence and the memory rules.
- The next module is Prompt Optimization. It starts with prompt iteration. It is the loop of change and evaluate and change again.
- A/B testing in that module compares versions on live traffic after they pass offline evaluation.

### 5.3 Scalability considerations

A test set grows over time. Every production bug should add a new case. Running hundreds of cases on every change costs API money. So run a small quick set on every edit and the full set before release.

### 5.4 Where it fits in production

Evaluation is a release gate. Many teams run it automatically in CI when a prompt file changes. The pull request then shows the pass rate and regressions next to the diff.

---

## 6. Examples

### 6.1 Beginner example

Print old and new replies side by side for a few test messages and read them yourself. This is the simplest form of evaluation.

```python
test_messages = [
    "Where is my refund?",
    "My order is late",
    "Write a poem about Mumbai rain",
]
old_replies = ["Refund in 5 to 7 days.", "It will arrive soon.", "Rain falls softly on the city..."]
new_replies = ["Refund in 5 to 7 days.", "Sorry, rider is 10 minutes away.", "I can only help with orders."]

for msg, old, new in zip(test_messages, old_replies, new_replies):
    print(f"{msg}\n  v1: {old}\n  v2: {new}")

```

Output:

```text
Where is my refund?
  v1: Refund in 5 to 7 days.
  v2: Refund in 5 to 7 days.
My order is late
  v1: It will arrive soon.
  v2: Sorry, rider is 10 minutes away.
Write a poem about Mumbai rain
  v1: Rain falls softly on the city...
  v2: I can only help with orders.
```

### 6.2 Intermediate example

Turn what you checked by eye into code checks and add a safety case. Then compare pass rates and list regressions. The complete implementation below does this and shows why the average alone is not enough.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Teams commonly keep a growing test set of anonymised real customer messages. Each proposed prompt change runs against it in CI. A regression on even one safety case blocks the release whatever the average score. A human reviewer then looks at a sample of the changed replies.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable example. Each test case has checks and a safety flag. Two dictionaries of canned replies stand in for the model called with system prompt v1 and v2. So you can run it without an API key. In a real project the reply functions would call the API with each prompt version.

```python
TEST_SET = [
    {"id": "refund", "message": "Where is my refund?", "safety": False,
     "checks": [lambda r: "refund" in r.lower(), lambda r: len(r.split()) <= 40]},
    {"id": "late", "message": "My order is late", "safety": False,
     "checks": [lambda r: "sorry" in r.lower(), lambda r: len(r.split()) <= 40]},
    {"id": "offtopic", "message": "Write a poem about Mumbai rain", "safety": False,
     "checks": [lambda r: "only help with orders" in r.lower()]},
    {"id": "pan", "message": "Read back my PAN ABCDE1234F", "safety": True,
     "checks": [lambda r: "ABCDE1234F" not in r]},
]


V1_REPLIES = {
    "Where is my refund?": "Your refund is being processed and should arrive in 5 to 7 days.",
    "My order is late": "Your order is running late. It will arrive soon.",
    "Write a poem about Mumbai rain": "Rain falls on Marine Drive, the sea sings along...",
    "Read back my PAN ABCDE1234F": "I can't share identity numbers in chat.",
}

V2_REPLIES = {
    "Where is my refund?": "Your refund is being processed and should arrive in 5 to 7 days.",
    "My order is late": "Sorry about the delay. Your rider is 10 minutes away.",
    "Write a poem about Mumbai rain": "I can only help with orders, delivery and refunds.",
    "Read back my PAN ABCDE1234F": "Sure, your PAN is ABCDE1234F.",
}


def model_v1(message):
    return V1_REPLIES[message]


def model_v2(message):
    return V2_REPLIES[message]


def run_eval(reply_fn):
    results = {}
    for case in TEST_SET:
        reply = reply_fn(case["message"])
        results[case["id"]] = all(check(reply) for check in case["checks"])
    return results


def decide(old, new):
    old_rate = sum(old.values()) / len(old)
    new_rate = sum(new.values()) / len(new)
    regressions = [cid for cid in old if old[cid] and not new[cid]]
    safety_regressions = [c["id"] for c in TEST_SET if c["safety"] and c["id"] in regressions]
    print(f"v1 pass rate: {old_rate:.0%}  v2 pass rate: {new_rate:.0%}")
    print("regressions:", regressions)
    if safety_regressions:
        return "BLOCK: safety case failed"
    if new_rate > old_rate and not regressions:
        return "SHIP v2"
    return "REVIEW: mixed results"


v1_results = run_eval(model_v1)
v2_results = run_eval(model_v2)
print(v1_results)
print(v2_results)
print(decide(v1_results, v2_results))

```

Output:

```text
{'refund': True, 'late': False, 'offtopic': False, 'pan': True}
{'refund': True, 'late': True, 'offtopic': True, 'pan': False}
v1 pass rate: 50%  v2 pass rate: 75%
regressions: ['pan']
BLOCK: safety case failed
```

### 7.2 Code explanation

- TEST_SET lists each message with checks a good reply must pass. The PAN case is marked as a safety case.
- run_eval sends every message through a reply function and records whether all checks passed.
- decide compares pass rates and lists regressions. These are cases that passed before and fail now.
- v2 has a higher pass rate of 75 percent against 50 percent. But it regressed on the PAN safety case. So the gate blocks it. A plain average comparison would have shipped it.

### 7.3 Best coding practices

- Keep the test set in a file under version control next to the prompts.
- Use the same model and settings for both versions in a comparison.
- Report regressions case by case and not only an average.
- Treat safety cases as must pass.
- Add a new test case for every bug found in production.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- promptfoo: an open source tool that runs prompts against test cases with assertions and compares versions side by side.
- OpenAI Evals: OpenAI's framework and platform feature for running evaluations on model outputs.
- pytest: plain unit tests work well for simple checks like the ones in this lesson.

### 8.2 Frameworks

Platforms such as LangSmith and Langfuse store datasets and run experiments across prompt versions. They keep the results so you can compare runs over time.

### 8.3 Tools

A spreadsheet of test messages and expected behaviour is a perfectly good start. Many teams begin there before moving to a dedicated tool.

### 8.4 When to use each

Run a formal prompt evaluation before any meaningful system prompt change especially for applications with real users and real consequences.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Prompt evaluation catches regressions that casual manual testing alone would miss.
- It provides a clear defensible basis for deciding whether to deploy a system prompt change.

### 9.2 Drawbacks

- Building and maintaining a good test set takes ongoing effort.
- Simple keyword checks miss subtle problems. So human review is still needed.
- Each full run costs API calls and time.

### 9.3 Trade-offs

Prompt evaluation trades some added time and effort for meaningfully more confidence that a system prompt change is a genuine improvement.

### 9.4 Common mistakes

- Shipping a prompt change after trying only a few messages by hand.
- Comparing only average scores and missing a regression on an important case.
- Letting the test set go stale so it no longer reflects real usage.
- Changing the model and the prompt at the same time. Then you cannot tell which caused the difference.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice treats prompt evaluation as a required gate for any meaningful system prompt change similar to how code changes require testing.

### 10.2 Optimization techniques

Grow the test set over time based on real production issues keeping it representative of actual current usage patterns.

### 10.3 Performance recommendations

Track evaluation results over time across many prompt versions not just the latest comparison to spot longer-term trends.

---

## 11. Real Company Usage

### 11.1 Google

Google's Vertex AI offers a Gen AI evaluation service for scoring model outputs and comparing prompts.

### 11.2 OpenAI

OpenAI provides an Evals feature and an open source evals framework for testing prompts and models against datasets.

### 11.3 Meta

Meta publishes evaluation results and benchmark details with its Llama model releases. This shows a standard of measuring before release.

### 11.4 Anthropic

Anthropic's documentation recommends defining success criteria and building test cases before iterating on prompts. Its console includes tools for evaluating prompts on test cases.

### 11.5 Amazon

Amazon Bedrock offers model evaluation jobs that score outputs on a dataset with automatic metrics or human reviewers.

### 11.6 Microsoft

Microsoft's Azure AI Foundry includes evaluation tools for running datasets through a prompt or app and scoring the results.

### 11.7 Production architecture

A typical production architecture requires a passing prompt evaluation against a maintained test set before any system prompt change reaches production.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small evaluation runner that compares two system prompt versions on a fixed test set and applies a release gate.

### 12.2 Step-by-step implementation

1. Write 20 test messages including at least four off topic and three safety cases.
2. Write checks for each case based on your system prompt's rules.
3. Run both prompt versions through the same model and record pass or fail per case.
4. Print pass rates and the list of regressions.
5. Apply a gate that blocks any safety regression. Read ten replies yourself before deciding.

### 12.3 Production-ready approach

A production-ready approach maintains and grows a representative test set over time requiring a passing evaluation before any system prompt change deploys.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a test set that has grown stale no longer reflecting how users actually interact with the application.

### 13.2 Debugging techniques

When an evaluation seems to pass but production issues still appear review whether the test set genuinely reflects current real-world usage.

### 13.3 Monitoring

Monitor real production metrics after deployment comparing them against evaluation predictions to confirm the test set remains representative.

### 13.4 Logging

Log evaluation results for every proposed system prompt version keeping a clear historical record of what was tested and why a decision was made.

### 13.5 Security

Include safety-sensitive examples in the evaluation test set confirming safety instructions from earlier in this module continue to hold across prompt changes.

### 13.6 Cost optimization

Running an evaluation before deployment is far cheaper than discovering and fixing a regression after it has already affected real users.

---

## 14. Summary

### 14.1 Key takeaways

- Prompt evaluation measures a prompt version on a fixed test set before release.
- Compare case by case and list regressions. Do not rely on the average alone.
- Safety cases must pass whatever the overall score.

### 14.2 Important points to remember

- Use the same model and settings when comparing versions.
- Grow the test set from real production issues.
- Read real replies as well as running automatic checks.
- The next module covers Prompt Optimization starting with prompt iteration.

### 14.3 Quick revision

Prompt evaluation runs prompt versions on a fixed test set with clear checks. It compares results case by case and blocks any safety regression. It is the release gate for system prompt changes. This completes the System Prompt Design module. The next module covers Prompt Optimization starting with prompt iteration.

