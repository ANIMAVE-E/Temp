# Regression Testing

*AI Engineer › Prompting & APIs › Prompt Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/regression-testing

The previous lesson covered benchmarking comparing candidates against a shared reference. This lesson covers regression testing applying that same comparison idea specifically to catching quality drops whenever a prompt or system changes over time.

![A new prompt change proposed automatically compared against a prior known-good baseline resulting in any quality drop caught before deployment](../images/regression-testing/1785909345155-50142262.png)

*This is exactly what regression testing does: automatically comparing a new change against a known-good baseline catching any quality drop before it reaches production.*

---

## 1. Introduction

### 1.1 What is it?

Regression testing means running every proposed prompt or system change against a fixed test suite comparing results against a known-good baseline to catch any quality drop.

### 1.2 Why does it exist?

Regression testing exists because a change intended to fix one problem can accidentally break something that previously worked fine and only comparing against a stable baseline reliably catches this.

### 1.3 Why should you learn it?

For any prompt reused in production regression testing is essential for making changes with confidence rather than risking an unnoticed quality regression reaching real users.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A car manufacturer testing a new part against the exact same safety checks used for every previous model not just checking whether the new part alone seems fine is doing the same kind of comparative verification as regression testing.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team fixed one specific complaint about their prompt only to discover weeks later it had quietly broken a different previously working case. Building a regression test suite would have caught the break immediately before it ever reached production.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Benchmarking covered in the previous lesson compares different candidates fairly. Regression testing applies that same comparison specifically across time catching when a new version performs worse than an established baseline.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Regression | A new version performing worse than a previous known-good baseline |
| Baseline | The established trusted reference score a new version gets compared against |
| Regression test suite | A fixed set of test cases used consistently to catch quality drops |

### 3.2 Fundamental principles

Forward only testing checks whether the new version looks good on its own. Regression testing compares the new version with a known good baseline case by case. The case by case part matters. A new prompt can fix two old failures and break two passing cases and the average score stays the same. Only a per case comparison shows that something that used to work is now broken.

![Forward-only testing checking only the new version's own quality compared with regression testing checking the new version against a known-good baseline](../images/regression-testing/1785909347372-373193740.png)

*This comparison shows exactly why regression testing matters: a new version can look fine on its own while still performing worse than what it is replacing.*

### 3.3 Important components

- A fixed regression test suite reused consistently across every comparison.
- A known-good baseline score the established reference every new version gets checked against.
- A comparison rule flagging any case where the new version scores meaningfully worse.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Maintain a fixed test suite with a known-good baseline.
> - Run every new prompt version against that suite.
> - Compare results against the baseline score.
> - Flag any case where the new version scores worse.

### 4.2 Internal processing

LLM applications regress for reasons that ordinary software does not. Outputs vary between runs so a test can fail by chance. Pin the model to a dated snapshot version where the provider offers one and use temperature 0 for tests so a silent provider update does not change behaviour under you. For cases where wording naturally varies check for required facts or use a judge model instead of exact string matching. When a case is flaky run it a few times and look at the pass rate.

![Maintaining a fixed test suite with a known-good baseline running every new prompt version against it comparing results against the baseline flagging any case scoring worse](../images/regression-testing/1785909350242-510332563.png)

*This flow is exactly the disciplined process behind catching a regression before it ever reaches production.*

### 4.3 Data flow

Common causes of a regression include an edit intended to fix one case breaking another a model provider update changing behavior unexpectedly and a dependency or retrieved content source changing.

![Common causes of a regression including an edit intended to fix one case breaking another a model provider update changing behavior unexpectedly and a dependency or retrieved content source changing](../images/regression-testing/1785909352545-595568928.png)

*Recognizing these common causes is exactly what helps diagnose a regression quickly once one is detected.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A team proposing a prompt or system change runs a regression test suite automatically on every change. Results get compared against the established baseline and the change gets approved only if no regression is detected.

![A team proposing a prompt or system change regression test suite running automatically on every change results compared against the established baseline change approved only if no regression detected](../images/regression-testing/1785909354562-629338114.png)

*This end-to-end view is exactly how regression testing fits as a required gate protecting against quietly shipping a quality drop.*

### 5.2 Component interaction

- The next lesson covers golden datasets: the curated test data that regression testing depends on.
- Benchmarking from the previous lesson compares candidates side by side. Regression testing compares one system with its own past.
- It is the deployment gate for everything measured in this module. A prompt change ships only when relevance faithfulness and the fixed test cases have not dropped.

### 5.3 Scalability considerations

An automated regression test suite scales efficiently letting a team confidently test many future changes quickly without manual re-verification each time.

### 5.4 Where it fits in production

Production teams run regression testing as an automated required gate for every meaningful prompt or system change similar to how software teams run regression tests on code.

---

## 6. Examples

### 6.1 Beginner example

Your support prompt passes 10 of 10 fixed test cases. You edit the prompt to make answers shorter. You rerun the same 10 cases and 9 pass. The case that broke is the one about cancellation charges because the shorter prompt now leaves out the fee. You fix the prompt before shipping.

### 6.2 Intermediate example

A team fixes a complaint that the bot was too formal in Hindi replies. The regression suite shows the new prompt also stopped including the order ID in English replies. The per case report names the exact cases that broke so the fix takes minutes.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team's automated regression suite catches that a routine model provider update unexpectedly changed the behavior of a previously reliable prompt alerting the team before the issue reached real customers.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a regression test that compares a new prompt version with a baseline case by case. It exits with code 1 when a regression is found so a CI pipeline can block the change.

```python
import sys

suite = [
    {"id": "refund-time", "must_include": ["5 business days"], "must_not_include": []},
    {"id": "return-window", "must_include": ["30 days"], "must_not_include": []},
    {"id": "free-shipping", "must_include": ["free shipping"], "must_not_include": ["not", "don't"]},
]


def passes(response, case):
    text = f" {response.lower()} "
    has_all = all(k.lower() in text for k in case["must_include"])
    has_none = not any(f" {k.lower()} " in text for k in case["must_not_include"])
    return has_all and has_none


def run_suite(responses):
    return {case["id"]: passes(r, case) for r, case in zip(responses, suite)}


def compare(baseline, candidate, max_drop=0.0):
    broken = [cid for cid in baseline if baseline[cid] and not candidate[cid]]
    fixed = [cid for cid in baseline if not baseline[cid] and candidate[cid]]
    base_rate = sum(baseline.values()) / len(baseline)
    new_rate = sum(candidate.values()) / len(candidate)
    ok = not broken and new_rate >= base_rate - max_drop
    return ok, base_rate, new_rate, broken, fixed


baseline_responses = [
    "Your refund takes 5 business days.",
    "Returns are accepted within 30 days.",
    "Orders over 499 rupees get free shipping.",
]
new_version_responses = [
    "Refunds usually take about a week.",
    "Returns are accepted within 30 days.",
    "We don't currently offer free shipping.",
]

ok, base_rate, new_rate, broken, fixed = compare(run_suite(baseline_responses), run_suite(new_version_responses))
print(f"baseline pass rate {base_rate:.2f} | new pass rate {new_rate:.2f}")
print("newly broken:", broken)
print("newly fixed:", fixed)
print("PASS" if ok else "REGRESSION DETECTED")
sys.exit(0 if ok else 1)
```

Running this prints the following and exits with code 1:

```text
baseline pass rate 1.00 | new pass rate 0.33
newly broken: ['refund-time', 'free-shipping']
newly fixed: []
REGRESSION DETECTED
```

Note the free shipping case. A plain substring check would have passed "We don't currently offer free shipping" because the phrase free shipping appears in it. The must_not_include list catches that wrong answer.

### 7.2 Code explanation

- suite holds the fixed test cases. Each has an id plus phrases the answer must and must not contain.
- run_suite returns pass or fail for every case so results can be compared one case at a time.
- compare lists cases that were passing in the baseline and now fail and also any newly fixed cases. Any newly broken case fails the check even if the overall rate looks fine.
- sys.exit(1) on a regression lets GitHub Actions or any other CI tool stop the deployment automatically.

### 7.3 Best coding practices

- Store the baseline results with the prompt version and model snapshot they came from and update the baseline deliberately only after a reviewed improvement.
- Compare per case results and not only the average score.
- Pin the model version during tests so a provider update shows up as a clear deliberate change.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- promptfoo is an open source tool that runs prompt test suites from a config file and can run in CI on every pull request.
- DeepEval lets you write LLM test cases in a pytest style and run them in CI.
- LangSmith and similar evaluation platforms covered later in this category store datasets and compare experiment runs across versions.

### 8.2 Frameworks

Any CI system such as GitHub Actions or GitLab CI can run the regression script on every pull request that touches a prompt file. The automated evaluation pipeline from earlier in this module supplies the scores.

### 8.3 Tools

Golden datasets covered in the next lesson provide the stable curated test data most regression test suites depend on.

### 8.4 When to use each

Run regression testing for every meaningful prompt or system change reused in production treating it as a required gate rather than an optional check.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Regression testing catches quality drops before they reach production protecting against unnoticed regressions.
- It gives teams confidence to make prompt changes without fear of silently breaking something that previously worked.

### 9.2 Drawbacks

- Regression testing can only catch drops on cases actually covered by the test suite.
- An outdated regression suite can miss genuinely new failure modes not yet represented in the tests.

### 9.3 Trade-offs

Regression testing trades some ongoing test suite maintenance for meaningfully more confidence that prompt changes do not silently break existing quality.

### 9.4 Common mistakes

- Not updating the regression test suite as new failure modes are discovered in production.
- Setting the tolerance for acceptable score variation too loose letting genuine regressions slip through undetected.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice runs automated regression testing on every meaningful prompt or system change treating it as a required deployment gate.

### 10.2 Optimization techniques

Grow the regression suite over time by adding any real production issue as a new permanent test case preventing the same problem from recurring silently.

### 10.3 Performance recommendations

Automate regression testing as part of a continuous integration pipeline catching issues quickly with minimal manual effort.

---

## 11. Real Company Usage

### 11.1 Google

Vertex AI's Gen AI evaluation service lets you rerun the same evaluation dataset against a new prompt or model and compare the results with the earlier run.

### 11.2 OpenAI

OpenAI offers dated model snapshots so applications can pin a version and its Evals API lets you rerun the same eval whenever you change a prompt or move to a newer model.

### 11.3 Anthropic

Anthropic's prompt engineering documentation advises defining success criteria and building test cases before you start changing prompts so every change can be checked against them.

### 11.4 promptfoo

promptfoo is an open source prompt testing tool used by many teams to run assertions on model outputs in CI and to compare prompt versions side by side.

### 11.5 Amazon

Amazon Bedrock evaluation jobs can be rerun on the same prompt dataset for a new model or prompt so results can be compared across versions.

### 11.6 Microsoft

The azure-ai-evaluation SDK in Azure AI Foundry is a Python package so its evaluators can run inside any CI pipeline as part of a regression gate.

### 11.7 Production architecture

A typical production architecture requires a passing regression test suite before any prompt or system change can be deployed.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small regression testing tool comparing a new prompt version against an established baseline flagging any meaningful score drop.

### 12.2 Step-by-step implementation

1. Define a fixed suite of ten cases with required and forbidden phrases.
2. Save the baseline pass or fail result for each case.
3. Change the prompt and generate new responses for the same cases.
4. Compare case by case and fail the run if any passing case now fails.

### 12.3 Production-ready approach

A production-ready approach automates regression testing on every proposed change grows the test suite from real production issues and requires a passing result before deployment.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is an outdated regression suite that does not reflect current real-world usage missing a genuinely important new failure mode.

### 13.2 Debugging techniques

When a real production issue slips through despite passing regression tests add that exact case to the suite immediately preventing recurrence.

### 13.3 Monitoring

Monitor regression test results over time watching for a pattern of scores creeping downward even without triggering a hard failure.

### 13.4 Logging

Log every regression test run and its comparison against the baseline keeping a clear historical record of quality over time.

### 13.5 Security

Include safety-relevant test cases in the regression suite catching any change that might weaken safety instructions or guardrails.

### 13.6 Cost optimization

Catching a regression before deployment is far cheaper than the cost of fixing a quality issue after it has already reached real users.

---

## 14. Summary

### 14.1 Key takeaways

- Regression testing compares every new prompt or system change against a known-good baseline.
- It catches quality drops that a change might accidentally introduce before deployment.
- The test suite should grow over time based on real production issues discovered.

### 14.2 Important points to remember

- Require a passing regression test before any meaningful change deploys.
- Add every real production issue to the regression suite permanently.
- The next lesson covers golden datasets the curated test data regression testing depends on.

### 14.3 Quick revision

Regression testing compares every new prompt or system change against a known-good baseline catching quality drops before they reach deployment. The next lesson covers golden datasets the curated test data regression testing depends on.

