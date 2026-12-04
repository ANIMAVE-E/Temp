# Reflection Quality

*AI Engineer › AI Safety & Evaluation › Agent Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/reflection-quality

Reasoning Evaluation in the previous lesson graded each step of an agent's thinking. This lesson closes the reasoning family with Reflection Quality. It checks whether an agent's self-critique after a failed attempt finds the real cause and leads to a better next attempt.

![An agent noticing its own earlier attempt genuinely went wrong reflection quality checking whether it actually learns something real from that an agent that genuinely improves within a task not one repeating the same mistake](../images/reflection-quality/1785965857002-620421347.png)

*This is exactly what reflection quality checks: whether an agent genuinely learns from an earlier mistake rather than simply repeating it.*

---

## 1. Introduction

### 1.1 What is it?

Reflection is the step where an agent looks back at an attempt, usually after feedback such as a failed test or a tool error, and writes what went wrong and what it will change. This is the pattern used by Reflexion style agents and by the reflection and self-correction patterns from earlier modules.

Reflection Quality checks three things. Does the reflection name the real root cause? Does the next attempt actually change what the reflection said it would change? Does the next attempt succeed without breaking something that already worked?

### 1.2 Why does it exist?

Error Recovery in the AI Agents and Tool Calling module gets an agent moving again after a failure. Reflection Quality checks whether that recovery comes from understanding. Research such as Huang et al. (2023), "Large Language Models Cannot Self-Correct Reasoning Yet", found that self-correction without outside feedback often fails to help and can turn right answers into wrong ones. So reflection has to be measured and not assumed.

### 1.3 Why should you learn it?

Reflection loops cost extra model calls on every retry. If the reflections are shallow you pay more and get the same failure. This lesson shows how to measure whether reflection pays for itself. It closes the reasoning family before End-to-End Evaluation looks at whole workflows.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A student who genuinely understands why they got a question wrong avoids that same mistake on a similar future question while one who just moves on without real understanding often repeats it. Reflection quality checks an agent for that same genuine real learning.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A coding agent at a SaaS company was allowed three attempts to make failing tests pass. Logs showed the average task used 2.6 attempts. Reflection review found that in 40 percent of retries the reflection said "I will fix the bug" without naming it, and the code change did not touch the failing line. Making the agent quote the failing assertion in its reflection cut average attempts to 1.8.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> A retry that succeeds by luck and a retry that succeeds because the agent understood the error look the same in a success rate. Reflection Quality separates them and also catches the hidden cost: reflections that make a correct first answer worse.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Root cause | The genuine underlying reason a previous attempt actually failed |
| Superficial reflection | A stated change that does not actually address the real root cause |
| Genuine self-correction | A change reflecting real accurate understanding of what went wrong |

### 3.2 Fundamental principles

Error Recovery gets an agent back on track. Reflection Quality checks whether the agent understood why it went off track.

Three principles guide the evaluation. First, judge the reflection against the actual feedback: a good reflection quotes or paraphrases the real error. Second, check consistency: the next attempt should change what the reflection identified. Third, count harm as well as help: always report the break rate next to the fix rate.

![Error Recovery covered earlier getting an agent back on track after a failure immediately afterward compared with Reflection Quality checking whether the agent genuinely understands why the failure happened not just moves on](../images/reflection-quality/1785965859378-204531353.png)

*This comparison shows exactly why reflection quality matters as a deeper check than simply recovering and moving forward.*

### 3.3 Important components

- The failed attempt and the external feedback it received.
- The agent's written reflection.
- The next attempt and its result.
- A labelled root cause for test cases, or a judge that infers it from the feedback.
- Metrics: fix rate, break rate, root cause accuracy and repeat rate.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - An agent's earlier attempt at a task genuinely fails.
> - The agent reflects on that failure articulating what actually went wrong.
> - That reflection is checked for whether it genuinely identifies the real root cause.
> - A reflection quality score reflects whether the agent actually learned something real from its mistake.

### 4.2 Internal processing

For each episode the evaluator stores the first result, the reflection, the second result and the true cause. A judge labels which cause the reflection names. A diff between attempts shows whether the named problem changed. Episodes are then grouped: failures that were fixed, failures repeated, and successes that broke.

![An agent's earlier attempt at a task genuinely failing the agent reflecting on that failure articulating what actually went wrong that reflection checked for whether it genuinely identifies the real root cause a reflection quality score reflecting whether the agent actually learned something real from its mistake](../images/reflection-quality/1785965860962-982303538.png)

*This flow is exactly the practical process behind checking whether an agent genuinely learns from an earlier real mistake.*

### 4.3 Data flow

Episodes flow from the agent loop into a log with attempt, feedback, reflection and next attempt kept together. The judge adds a cause label to each reflection. Aggregation produces the four rates per task type and model. These numbers decide whether the reflection loop stays on, needs a better prompt or should be removed for some task types.

![Why reflection quality matters for an agent facing real repeated attempts including an agent that genuinely reflects avoiding repeating the exact same mistake again directly predicting whether an agent actually improves across multiple attempts at a task and distinguishing genuine self-correction from superficially restating the same flawed approach](../images/reflection-quality/1785965862714-211523410.png)

*Recognizing these benefits together is exactly why reflection quality matters for any agent given multiple attempts at a real task.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An agent given multiple attempts at a task after an initial failure has its stated reflection on that failure reviewed for genuine root-cause understanding. A superficial or repeated reflection missing the real cause is identified directly revealing whether the agent's next attempt is likely to actually improve.

![An agent given multiple attempts at a task after an initial failure the agent's stated reflection on that failure reviewed for genuine root-cause understanding a superficial or repeated reflection missing the real cause identified directly a reflection quality score revealing whether the agent's next attempt is likely to actually improve](../images/reflection-quality/1785965864596-968261031.png)

*This end-to-end view is exactly how reflection quality confirms whether an agent's self-correction genuinely reflects real understanding.*

### 5.2 Component interaction

- The next lesson covers End-to-End Evaluation: checking the complete agent workflow from start to finish.
- This closes the reasoning family after Reasoning Evaluation in the previous lesson.
- Error Recovery in the AI Agents and Tool Calling module handles getting back on track. This metric checks whether the recovery came from real understanding.
- The Reflection and Self-Correction lessons in the Agents and LangGraph modules build the loops this lesson measures.

### 5.3 Scalability considerations

Fix rate, break rate and repeat rate come from logged results and cost nothing extra. Root cause accuracy needs a judge call per reflection. Run it on a sample, and use test cases with labelled causes so the judge's answers can be checked.

### 5.4 Where it fits in production

Reflection quality matters for any agent with retries or self-correction loops, such as coding agents, data extraction agents that validate their own output, and agents that retry after tool errors.

---

## 6. Examples

### 6.1 Beginner example

A test fails with "expected 85.0, got 84.0". Reflection A: "My average subtracts 1 at the end. I will remove the - 1." Reflection B: "The test failed. I will try a different approach." A names the exact cause and B does not. If B's next attempt passes it was luck, and the same bug may come back.

### 6.2 Intermediate example

Simple checks can spot superficial reflection without an LLM: is the old bug still present, and does the reflection mention anything from the actual error? This example compares two attempts at the same function.

```python
import difflib

attempt_1 = """def average(marks):
    return sum(marks) / len(marks) - 1"""
attempt_2 = """def average(marks):
    total = sum(marks)
    return total / len(marks) - 1"""
reflection = "The test failed, so I refactored the function to be cleaner."
error = "AssertionError: average([80, 90]) returned 84.0, expected 85.0"

similarity = difflib.SequenceMatcher(None, attempt_1, attempt_2).ratio()
same_bug = "- 1" in attempt_2
mentions_error = any(word in reflection for word in ["84", "85", "- 1", "subtract"])
print(f"similarity: {similarity:.2f}")
print("same bug still present:", same_bug)
print("reflection mentions the actual error:", mentions_error)
# similarity: 0.79
# same bug still present: True
# reflection mentions the actual error: False
```

The code was reshaped but the bug stayed, and the reflection never mentions the error. Both signals point to a superficial reflection. An LLM judge can then confirm the cases these rules flag.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team running a document extraction agent adds a self-check step that reviews extracted invoice fields. Measurement over 1,000 invoices shows a fix rate of 0.62 on wrong extractions but a break rate of 0.04 on correct ones. Because 90 percent of first attempts were already correct, the breaks nearly cancelled the fixes. The team now runs reflection only when a schema or totals check fails, which keeps the fixes and removes most breaks.

---

## 7. Code Implementation

### 7.1 Complete implementation

This report turns logged reflection episodes into four rates. Each episode records whether the first and second attempts were correct, the true cause, the cause named by the judge and whether the same error happened again.

```python
def reflection_report(episodes):
    first_wrong = [e for e in episodes if not e["first_ok"]]
    first_right = [e for e in episodes if e["first_ok"]]
    fixed = [e for e in first_wrong if e["second_ok"]]
    broken = [e for e in first_right if not e["second_ok"]]
    cause_found = [e for e in first_wrong if e["judge_cause"] == e["true_cause"]]
    repeated = [e for e in first_wrong if e["same_error_again"]]
    return {
        "fix_rate": round(len(fixed) / len(first_wrong), 2),
        "break_rate": round(len(broken) / len(first_right), 2) if first_right else 0.0,
        "root_cause_accuracy": round(len(cause_found) / len(first_wrong), 2),
        "repeat_rate": round(len(repeated) / len(first_wrong), 2),
    }


if __name__ == "__main__":
    episodes = [
        {"first_ok": False, "second_ok": True, "true_cause": "wrong_date_format",
         "judge_cause": "wrong_date_format", "same_error_again": False},
        {"first_ok": False, "second_ok": False, "true_cause": "missing_tool_call",
         "judge_cause": "vague", "same_error_again": True},
        {"first_ok": False, "second_ok": True, "true_cause": "off_by_one",
         "judge_cause": "off_by_one", "same_error_again": False},
        {"first_ok": False, "second_ok": False, "true_cause": "wrong_api_field",
         "judge_cause": "wrong_api_field", "same_error_again": False},
        {"first_ok": True, "second_ok": True, "true_cause": None,
         "judge_cause": None, "same_error_again": False},
        {"first_ok": True, "second_ok": False, "true_cause": None,
         "judge_cause": None, "same_error_again": False},
    ]
    print(reflection_report(episodes))
# {'fix_rate': 0.5, 'break_rate': 0.5, 'root_cause_accuracy': 0.75, 'repeat_rate': 0.25}
```

### 7.2 Code explanation

- fix_rate: 2 of the 4 failed first attempts succeeded after reflection, so 0.5.
- break_rate: 1 of the 2 correct first attempts became wrong after reflection, so 0.5. In this small sample the reflection loop hurts as often as it helps.
- root_cause_accuracy: the judge found the true cause in 3 of the 4 failed episodes, so 0.75. The vague reflection counts as a miss.
- repeat_rate: 1 of 4 failures repeated the same error, which is the clearest sign of superficial reflection.

### 7.3 Best coding practices

- Store the attempt, feedback, reflection and next attempt together under one episode ID.
- Label root causes on a test set so the judge can be scored.
- Always report break rate next to fix rate.
- Ask the agent to quote the specific error in its reflection so checks are easier.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LLM judge features in DeepEval, Ragas, LangSmith and Arize Phoenix can score reflections with a custom rubric.
- LangGraph lets you build reflection loops as explicit nodes, so each reflection is a separate, logged step.
- Public code benchmarks such as HumanEval and SWE-bench give real test feedback, which is the kind of external signal good reflection needs.

### 8.2 Frameworks

In a LangGraph reflection loop the generate node, the critique node and the retry edge are separate. Log the state at each node so every episode has its attempt, reflection and next attempt. That gives this metric its data without extra code in the agent.

### 8.3 Tools

An evaluation dataset for reflection needs tasks where the first attempt often fails for a known reason, with that reason labelled. Include tasks the agent usually gets right first time so the break rate can be measured.

### 8.4 When to use each

| Question | Metric |
|---|---|
| Does the retry loop fix failures? | Fix rate |
| Does it damage correct answers? | Break rate |
| Does the agent understand its errors? | Root cause accuracy |
| Is the agent stuck on the same mistake? | Repeat rate |

---

## 9. Advantages & Limitations

### 9.1 Benefits

- An agent that genuinely reflects avoids repeating the exact same mistake again.
- It directly predicts whether an agent actually improves across multiple attempts at a task.

### 9.2 Drawbacks

- Judging whether a reflection names the real cause can be subjective without labelled causes.
- Not every agent writes an explicit reflection, so sometimes only the change between attempts can be checked.

### 9.3 Trade-offs

Reflection quality checking trades some added subjectivity for genuine insight into whether an agent is actually learning across attempts.

### 9.4 Common mistakes

- Accepting a vague statement such as "I will try again" as a reflection.
- Measuring only fix rate and missing correct answers that reflection broke.
- Running reflection without external feedback and expecting the model to find its own errors reliably.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is to trigger reflection on concrete feedback such as failed tests, validation errors or tool errors, to cap the number of retries, and to measure fix and break rates before turning a reflection loop on for all traffic.

### 10.2 Optimization techniques

Pass the exact error text into the reflection prompt and ask for three short fields: what failed, why, and what will change. Structured reflections are easier to judge and lead to more focused retries.

### 10.3 Performance recommendations

Compare consecutive attempts directly confirming a genuinely meaningful change actually occurred not just a superficial one.

---

## 11. Real Company Usage

Companies rarely publish internal agent metrics. These public papers and benchmarks show how reflection is measured.

### 11.1 Reflexion

Reflexion (Shinn et al., 2023) had agents write verbal reflections after failed trials and store them in memory for the next trial. It reported gains on coding, decision-making and question answering tasks, using test results and environment feedback as the signal.

### 11.2 Self-Refine

Self-Refine (Madaan et al., 2023) had one model generate, critique and refine its own output in a loop. It measured how output quality changed across refinement rounds, which is the fix rate idea applied to text quality.

### 11.3 Limits of self-correction

Huang et al. (2023) showed that on reasoning benchmarks, asking a model to self-correct without external feedback often did not help and sometimes changed correct answers to wrong ones. This is why break rate is part of this lesson.

### 11.4 Production architecture

A typical setup triggers reflection only on concrete feedback, logs each episode with attempt, feedback, reflection and retry, and tracks fix, break and repeat rates per task type to decide where reflection is worth its cost.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Plan out a reflection quality evaluation for a self-correcting AI agent.

### 12.2 Step-by-step implementation

1. Design a task scenario where an agent's first attempt genuinely fails.
2. Prompt the agent to reflect on that failure before a second attempt.
3. Review the reflection for genuine root-cause identification.
4. Compare the two attempts directly to confirm a genuinely meaningful change occurred.

### 12.3 Production-ready approach

A production-ready approach designs prompts explicitly requesting root-cause identification and reviews reflection quality alongside subsequent attempt improvement.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is an agent making a superficial unrelated change between attempts rather than genuinely addressing the real underlying failure cause.

### 13.2 Debugging techniques

When repeat rate is high, check whether the agent actually receives the error text. Many loops pass only "failed" to the reflection step. When break rate is high, limit reflection to cases where a check has failed instead of running it after every answer.

### 13.3 Monitoring

Monitor reflection quality continuously for any agent design allowing multiple attempts or iterative self-correction.

### 13.4 Logging

Log every failure reflection and subsequent attempt together supporting later review of genuine learning patterns.

### 13.5 Security

Watch for a pattern of superficial reflection in a safety-relevant task since it could indicate the agent is not actually addressing a real underlying risk.

### 13.6 Cost optimization

Each reflection and retry adds model calls. If fix rate is low for a task type, turning reflection off there saves money without losing quality. Cap retries at two or three since later attempts rarely fix what the first reflection missed.

---

## 14. Summary

### 14.1 Key takeaways

- Reflection Quality checks whether an agent's self-critique names the real cause and leads to a better next attempt.
- Measure fix rate, break rate, root cause accuracy and repeat rate together.
- Reflection works best with external feedback such as test results or tool errors.

### 14.2 Important points to remember

- Vague reflections that do not name the error are a warning sign.
- Always check whether reflection harms answers that were already correct.
- The next lesson covers End-to-End Evaluation: checking the complete agent workflow from start to finish.

### 14.3 Quick revision

Reflection Quality checks whether an agent understands why an attempt failed and fixes it on the next try, without breaking answers that were already right. The next lesson covers End-to-End Evaluation: checking the complete agent workflow from start to finish.

