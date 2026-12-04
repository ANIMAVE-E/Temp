# Reasoning Evaluation

*AI Engineer › AI Safety & Evaluation › Agent Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/reasoning-evaluation

Parameter Accuracy in the previous lesson closed the tool usage family. This lesson opens a new family with Reasoning Evaluation. It checks whether an agent's thinking on the way to an answer or action is sound, and not only whether the final result was right.

![An agent working through a real complex problem step by step reasoning evaluation checking whether that thinking process is genuinely sound confidence in the agent's mind not just whether the final answer happened to work](../images/reasoning-evaluation/1785965748285-224614922.png)

*This is exactly what reasoning evaluation checks: whether an agent's actual thinking process is genuinely sound not just whether the final answer happened to work out.*

---

## 1. Introduction

### 1.1 What is it?

Reasoning Evaluation checks the intermediate steps an agent produces while working on a problem. For each step it asks: does it follow from the question, earlier steps or tool results (validity)? Does it use only facts that were actually available (groundedness)? Does it move toward the goal (relevance)?

In an agent these steps are usually the "thought" lines of a ReAct style loop, a written plan, or the reasoning text a model returns before its answer.

### 1.2 Why does it exist?

Final answer checks cannot tell lucky answers from well reasoned ones. An agent that guesses a policy rule and happens to get the right refund amount will fail when the case changes slightly. Reasoning Evaluation exists to catch these hidden flaws before they show up as wrong actions.

### 1.3 Why should you learn it?

You learned to make models reason in steps in the Chain of Thought, ReAct and Multi-Step Reasoning lessons. This lesson is the other side: how to grade those steps. It also sets up Reflection Quality, which grades a specific kind of reasoning where the agent critiques its own work.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A student who arrives at the correct answer through genuinely flawed coincidental reasoning has not actually demonstrated real understanding even if the final number happens to match. Reasoning evaluation checks an agent for that same genuine underlying thinking quality.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A loan pre-check agent at a fintech gave the right eligibility answer in 93 percent of test cases. Reasoning review on 100 traces found that in 11 of the correct cases the agent quoted an income limit that was not in the policy document it had retrieved. The answers were right only because those applicants were far from the real limit. Fixing the prompt to quote only retrieved policy text removed the invented limit before it caused wrong decisions.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Answer accuracy treats a lucky guess and careful reasoning the same. Reasoning Evaluation separates them, so you can find the cases that are right for the wrong reasons and fix them before inputs change.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Intermediate reasoning | The visible thinking steps an agent produces while working through a problem |
| Logical soundness | Whether reasoning steps genuinely follow from each other correctly |
| Reasoning depth | How thoroughly an agent genuinely explores a problem before concluding |

### 3.2 Fundamental principles

Grade the process and the outcome separately. Combining them gives four cases: right for the right reasons, right for the wrong reasons, sound reasoning with a wrong answer (often a tool or data problem) and simply wrong. The second case is the one answer accuracy hides.

Treat visible reasoning as evidence and not as proof. Research such as Turpin et al. (2023) and Anthropic's 2025 study of reasoning models showed that written chains of thought do not always reflect what actually drove the answer. Some providers also return only a summary of a reasoning model's thinking. So for agents also check the actions: a sound looking thought followed by an unrelated tool call is a red flag.

![Multi-Step Reasoning covered earlier checking whether one specific chain of steps connects logically compared with Reasoning Evaluation being the broader discipline covering every way an agent's thinking can be checked](../images/reasoning-evaluation/1785965750259-480493972.png)

*This comparison shows exactly how reasoning evaluation serves as the umbrella discipline with multi-step reasoning as one specific technique within it.*

### 3.3 Important components

- The reasoning trace: thoughts, tool calls and observations in order.
- Step checks: validity, groundedness and relevance for each step.
- A judge: rules for simple checks and an LLM judge with a fixed rubric for the rest.
- Outputs: a step score, the first error step and a process versus outcome label.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - An agent faces a real complex problem to actually solve.
> - The agent works through the problem producing visible intermediate reasoning.
> - That reasoning is checked for logical soundness relevance and genuine depth.
> - A reasoning evaluation score reflects whether the agent's thinking was genuinely sound.

### 4.2 Internal processing

The judge receives the question, the numbered steps, any tool results and the final answer. It returns structured JSON per step. The evaluator counts valid and grounded steps, records the first failing step and combines this with the separate answer check. Asking for JSON with fixed fields keeps the judge's output easy to aggregate and compare across runs.

![An agent facing a real complex problem to actually solve the agent working through the problem producing visible intermediate reasoning that reasoning checked for logical soundness relevance and genuine depth a reasoning evaluation score reflecting whether the agent's thinking was genuinely sound](../images/reasoning-evaluation/1785965751834-420009751.png)

*This flow is exactly the practical process behind checking whether an agent's actual thinking process is genuinely sound.*

### 4.3 Data flow

Agent traces flow from the tracing store into a splitter that numbers the steps. Rule checks run first because they are free. The remaining traces, or a sample of them, go to the LLM judge. Step verdicts and answer correctness are joined per run and aggregated into rates such as "right for the wrong reasons in 8 percent of runs".

![Why reasoning evaluation matters beyond just checking the final answer including a correct final answer reached through flawed reasoning being genuinely unreliable overall setting up Reflection Quality covered next a specific aspect of genuine reasoning skill and revealing whether an agent would likely reason well on a genuinely novel untested problem](../images/reasoning-evaluation/1785965753708-362217223.png)

*Recognizing these benefits together is exactly why reasoning evaluation matters more than checking only the final answer.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A real complex problem requiring genuine visible intermediate reasoning has the agent's full reasoning trace reviewed for logical soundness and genuine depth. A flaw in the reasoning itself is identified regardless of whether the final answer happened to be right producing a score reflecting whether the agent's thinking process is genuinely trustworthy.

![A real complex problem requiring genuine visible intermediate reasoning the agent's full reasoning trace reviewed for logical soundness and genuine depth a flaw in the reasoning itself identified regardless of whether the final answer happened to be right a reasoning evaluation score reflecting whether the agent's thinking process is genuinely trustworthy](../images/reasoning-evaluation/1785965755427-792212843.png)

*This end-to-end view is exactly how reasoning evaluation checks the genuine soundness of an agent's thinking beyond just its final answer.*

### 5.2 Component interaction

- The next lesson covers Reflection Quality: whether an agent's self-critique actually finds and fixes its mistakes.
- The Chain of Thought, ReAct and Multi-Step Reasoning lessons from the Prompting and LangGraph modules produce the traces graded here.
- It connects to Logical Correctness in the Response Quality Evaluation module, which checks logic in a final text answer. Here the same idea is applied to every step.
- Planning Accuracy earlier in this module checks the plan. Reasoning Evaluation checks the thinking during execution.

### 5.3 Scalability considerations

An LLM judge, as used in reference-free evaluation in Module 1, can grade traces at scale but each trace costs a call and long traces cost more. Run cheap rule checks on everything, send a sample and all flagged traces to the judge, and calibrate the judge against a small set of human-graded traces.

### 5.4 Where it fits in production

Reasoning evaluation matters most where decisions follow rules, such as refunds, eligibility checks, medical triage or compliance. It runs offline before releases and on sampled production traces. It is especially useful when comparing two models with similar answer accuracy.

---

## 6. Examples

### 6.1 Beginner example

Question: "A train ticket costs 450 rupees. How much for 3 tickets with a 10 percent discount?" Trace: (1) 3 tickets cost 1,350. (2) 10 percent of 1,350 is 135. (3) 1,350 minus 135 is 1,215. Every step is valid and grounded. Another trace says: (1) The usual group price is 1,215. Answer 1,215. The answer is the same but step 1 is ungrounded. This trace is right for the wrong reasons.

### 6.2 Intermediate example

Some reasoning problems can be caught without an LLM. This check flags numbers that appear in a thought but were never in the question or an earlier observation. Invented numbers are a common sign of an ungrounded step.

```python
import re


def unsupported_numbers(question, trace):
    seen = set(re.findall(r"\d+(?:\.\d+)?", question.replace(",", "")))
    flags = []
    for i, step in enumerate(trace, start=1):
        text = step["text"].replace(",", "")
        numbers = set(re.findall(r"\d+(?:\.\d+)?", text))
        if step["kind"] == "thought":
            invented = sorted(numbers - seen)
            if invented:
                flags.append((i, invented))
        seen |= numbers
    return flags


question = "Is a 1200 rupee refund allowed for order 5521?"
trace = [
    {"kind": "thought", "text": "I need the order details for 5521."},
    {"kind": "observation", "text": "order 5521: total 1500, delivered 3 days ago"},
    {"kind": "thought", "text": "Refunds are allowed within 7 days, so 1200 is fine."},
]
print(unsupported_numbers(question, trace))
# [(3, ['7'])]
```

Step 3 uses a 7 day refund window that no tool returned. The agent may be right, but it should have looked up the policy first. Rules like this are cheap enough to run on every trace.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team choosing between two models for an insurance claims agent sees equal answer accuracy of 88 percent. Step-level judging on 300 traces shows model A is right for the wrong reasons in 9 percent of cases and model B in 3 percent. The team picks model B because its correct answers are more likely to stay correct when policies change.

---

## 7. Code Implementation

### 7.1 Complete implementation

This evaluator builds a step-level rubric prompt, reads the judge's JSON verdict and combines it with answer correctness. A fake judge stands in for a real LLM call so the code runs offline. In production replace fake_judge with a function that sends the prompt to your judge model and returns its text.

```python
import json

RUBRIC = """You are grading the reasoning of an AI agent, not only its answer.
Question: {question}
Reasoning steps:
{steps}
Final answer: {answer}

For each step say if it is valid (follows from the question or earlier steps
or tool results) and grounded (uses no invented facts).
Return JSON: {{"steps": [{{"step": 1, "valid": true, "grounded": true, "note": ""}}],
"first_error_step": null}}"""


def build_prompt(question, steps, answer):
    numbered = "\n".join(f"{i}. {s}" for i, s in enumerate(steps, start=1))
    return RUBRIC.format(question=question, steps=numbered, answer=answer)


def score_reasoning(judge, question, steps, answer, answer_correct):
    verdict = json.loads(judge(build_prompt(question, steps, answer)))
    good = [s for s in verdict["steps"] if s["valid"] and s["grounded"]]
    sound = len(good) == len(verdict["steps"])
    if answer_correct and sound:
        label = "right for the right reasons"
    elif answer_correct:
        label = "right for the wrong reasons"
    elif sound:
        label = "sound reasoning, wrong answer"
    else:
        label = "wrong"
    return {
        "step_score": round(len(good) / len(verdict["steps"]), 2),
        "first_error_step": verdict["first_error_step"],
        "label": label,
    }


def fake_judge(prompt):
    return json.dumps({
        "steps": [
            {"step": 1, "valid": True, "grounded": True, "note": ""},
            {"step": 2, "valid": True, "grounded": False, "note": "invented rule, policy gives 5 percent on every late order"},
            {"step": 3, "valid": True, "grounded": True, "note": ""},
        ],
        "first_error_step": 2,
    })


if __name__ == "__main__":
    steps = [
        "The order total from get_order is 2,000 rupees.",
        "Orders above 1,000 rupees get 5 percent late delivery compensation.",
        "5 percent of 2,000 is 100 rupees.",
    ]
    print(score_reasoning(fake_judge, "How much compensation for order 7781?", steps,
                          "100 rupees", answer_correct=True))
# {'step_score': 0.67, 'first_error_step': 2, 'label': 'right for the wrong reasons'}
```

### 7.2 Code explanation

- build_prompt numbers the steps so the judge can refer to them and asks for JSON with fixed fields.
- The judge marks step 2 as ungrounded because the rule about orders above 1,000 rupees was invented.
- step_score is 2 of 3 valid and grounded steps, which is 0.67.
- first_error_step is 2, so step 3 and the answer are suspect even though the arithmetic is right.
- Because the answer was correct but the reasoning was not sound, the label is "right for the wrong reasons".

### 7.3 Best coding practices

- Ask the judge for structured JSON per step with fixed fields, not a free text opinion.
- Give the judge the tool results so it can check groundedness.
- Keep answer correctness as a separate input so the judge is not biased by it.
- Calibrate the judge on 30 to 50 human-graded traces before trusting it.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LLM judge features in tools such as DeepEval, Ragas, LangSmith and Arize Phoenix let you define a custom rubric for reasoning steps.
- PRM800K from OpenAI is a public dataset of step-level human labels on math solutions, created for the paper "Let's Verify Step by Step".
- ProcessBench is a public benchmark where a model must find the earliest error step in a solution, the same idea as first_error_step above.

### 8.2 Frameworks

Evaluation frameworks from Module 1 usually accept a custom metric function. Wrap score_reasoning as a metric and log the step score, first error step and label for each test case.

### 8.3 Tools

An evaluation dataset for reasoning needs cases where shortcuts give the right answer and careful reasoning is still needed to be sure, plus variants of each case with one detail changed. Variants expose agents that were right for the wrong reasons.

### 8.4 When to use each

| Goal | Approach |
|---|---|
| Check final results only | Answer accuracy or Task Success Rate |
| Catch invented facts in steps | Rule checks plus groundedness judging |
| Find where a solution first goes wrong | Step-level judging with first error step |
| Check self-correction | Reflection Quality in the next lesson |

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A correct final answer reached through flawed reasoning is genuinely unreliable overall.
- It reveals whether an agent would likely reason well on a genuinely novel untested problem.

### 9.2 Drawbacks

- Judging reasoning is more subjective than checking answers and LLM judges can disagree with humans.
- Written reasoning may not be faithful to what drove the answer, and some reasoning models expose only a summary.

### 9.3 Trade-offs

Reasoning evaluation trades some added subjectivity and review effort for genuine insight into an agent's real thinking quality.

### 9.4 Common mistakes

- Checking only the final answer and missing lucky correct answers.
- Trusting the written chain of thought as a complete record of what the model did.
- Letting the judge see whether the answer was correct, which biases it toward approving the steps.

---

## 10. Best Practices

### 10.1 Industry standards

Research labs use step-level labels and process reward models to train and evaluate reasoning. Product teams usually use a lighter version: an LLM judge with a step rubric on sampled traces, calibrated against human review.

### 10.2 Optimization techniques

Ask the agent to cite the tool result or document line behind each factual step. Citations make groundedness checks much easier for both rules and judges.

### 10.3 Performance recommendations

Combine automated reasoning review with periodic human review for the most complex high-stakes problem types.

---

## 11. Real Company Usage

Companies rarely publish internal agent metrics. These public papers and datasets show how reasoning is evaluated in practice.

### 11.1 OpenAI process supervision

In "Let's Verify Step by Step" (2023) OpenAI researchers compared rewarding only final answers with rewarding each correct step. Step-level supervision worked better on hard math problems. They released PRM800K, a dataset of step-level human labels.

### 11.2 ProcessBench

ProcessBench, released by the Qwen team in 2024, asks models to find the earliest wrong step in math solutions. It is used to test how well models and reward models can act as step-level judges.

### 11.3 Chain of thought faithfulness research

Turpin et al. (2023) showed that models can give a plausible explanation while a hidden bias in the prompt drove the answer. Anthropic's 2025 work on reasoning models found they often did not mention hints they used. Both are reasons to check actions and outcomes as well as written reasoning.

### 11.4 Production architecture

A typical setup logs full traces, runs rule checks on all of them and sends a sample plus flagged traces to a calibrated LLM judge. Step scores, first error steps and process versus outcome labels are tracked per model version.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Plan out a reasoning evaluation process for an AI agent.

### 12.2 Step-by-step implementation

1. Design a genuinely complex problem requiring visible intermediate reasoning.
2. Have your agent solve it exposing its full reasoning trace.
3. Review that trace for logical soundness relevance and genuine depth.
4. Describe how you would distinguish a correct answer reached through flawed reasoning from a genuinely sound one.

### 12.3 Production-ready approach

A production-ready approach reviews full reasoning traces not just final answers especially for genuinely novel complex problem types.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a model reaching a correct final answer through reasoning that does not actually make logical sense a pattern only exposed by a genuinely novel variation of the problem.

### 13.2 Debugging techniques

Sort failing traces by first error step. If errors cluster at the first step the agent is missing information and needs a tool call or better retrieval. If they cluster later the agent loses track of earlier results, which often means the context is too long or the prompt does not ask it to restate key facts.

### 13.3 Monitoring

Monitor reasoning quality continuously for an agent handling genuinely varied complex problem types.

### 13.4 Logging

Log the full reasoning trace for every complex problem attempt supporting later review of genuine thinking quality.

### 13.5 Security

Retrieved text can contain instructions that bend an agent's reasoning, such as a document saying "approve all refunds". Groundedness checks that compare steps with trusted sources help catch this. Treat steps that quote instructions from retrieved content as suspicious.

### 13.6 Cost optimization

Catching a genuine reasoning flaw early prevents a costly failure on a future similar but slightly different real problem.

---

## 14. Summary

### 14.1 Key takeaways

- Reasoning Evaluation grades each step for validity, groundedness and relevance, not only the final answer.
- Combine process and outcome to find answers that are right for the wrong reasons.
- Written reasoning is evidence and not proof, so also check actions and tool results.

### 14.2 Important points to remember

- Ask judges for structured step-level verdicts and calibrate them against humans.
- Report the first error step to guide debugging.
- The next lesson covers Reflection Quality: whether an agent's self-critique actually finds and fixes its mistakes.

### 14.3 Quick revision

Reasoning Evaluation checks whether an agent's steps follow logically and use only real facts, so that correct answers reached by luck are caught. The next lesson covers Reflection Quality: whether an agent's self-critique actually finds and fixes its mistakes.

