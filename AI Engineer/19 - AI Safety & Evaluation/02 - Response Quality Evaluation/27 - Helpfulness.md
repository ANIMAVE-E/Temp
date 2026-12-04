# Helpfulness

*AI Engineer › AI Safety & Evaluation › Response Quality Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/helpfulness

Information Density in the previous lesson closed the Conciseness family. This lesson opens a new family with Helpfulness. It checks whether a response actually moves the user closer to what they were trying to do and not just whether it is correct or on topic.

![A user facing a real problem they actually need solved helpfulness checking whether a response genuinely moves that user closer to solving it a response that actually serves the user not just one that sounds technically right](../images/helpfulness/1785956439913-484209766.png)

*This is exactly what helpfulness checks: whether a response genuinely moves a real user closer to solving their actual problem.*

---

## 1. Introduction

### 1.1 What is it?

Helpfulness asks one question. After reading this response is the user better able to reach their real goal? It combines several things you have already met in this module: relevance to the intent and correctness and completeness and a sensible length. It also adds judgement about the user's situation such as their likely skill level and what they will do next.

### 1.2 Why does it exist?

Correctness from earlier in this module checks whether facts and reasoning are true. A response can be fully correct and still useless. "Passwords must have 8 characters" is true but does not help someone locked out of their account. Helpfulness exists to judge the response against the user's goal rather than against the literal words of the question. It is also one of the three goals behind modern assistants: helpful and honest and harmless.

### 1.3 Why should you learn it?

Helpfulness is often the headline metric for a chat product and is the main signal behind RLHF training data. Knowing how to measure it well with rubrics and pairwise comparisons and human calibration is a core skill for AI engineers. It is also the parent concept for Actionability and User Satisfaction in the next two lessons.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> You ask a pharmacist whether you can take a cold tablet with your blood pressure medicine. He replies only that the tablet contains paracetamol. That is true but you still do not know whether it is safe for you. A helpful answer tells you yes or no and why and what to watch for. Helpfulness checks a model's answer for this deeper service.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A broadband provider's support bot scored 95 percent on correctness. Yet one in three users who asked "my internet is slow" opened a ticket within an hour. Helpfulness reviews showed the bot explained what affects speed in general but never asked for the router model or gave the user a single test to run. The answers were correct and on topic but they did not help.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Correctness and relevance check the response against the question. Helpfulness is needed to check it against the user's goal which is what actually decides whether the product worked.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Underlying need | The real goal behind the user's literal question |
| Surface answer | A response that matches the wording of the question but not the goal |
| Pointwise rating | Scoring one response alone on a scale such as 1 to 5 |
| Pairwise preference | Asking which of two responses is more helpful |
| Position bias | A judge's tendency to prefer the first or second answer regardless of content |
| Over-refusal | Refusing or hedging on a safe request which makes a response unhelpful |

### 3.2 Fundamental principles

Four principles shape helpfulness evaluation.

![Correctness covered earlier checking whether the facts and reasoning in an answer are true compared with Helpfulness checking whether an answer actually serves the user's real underlying need](../images/helpfulness/1785956442126-137038341.png)

*This comparison shows exactly why helpfulness matters as a broader more user-centered check than correctness alone.*

- Write down the user's goal for each test case. Judges become far more consistent when they know what the user was trying to do.
- Use pairwise comparison when choosing between prompts or models. People and LLMs judge "which is better" more reliably than an absolute score.
- Control judge bias. Swap answer order to remove position bias and watch for length bias from the Verbosity lesson.
- Count over-refusal as unhelpful. A safe question answered with "I can't help with that" is a failure.

### 3.3 Important components

- Test cases that pair a user message with the underlying goal.
- A rubric or pairwise prompt for the judge.
- A judge which can be human or an LLM calibrated against humans.
- Aggregated scores or win rates with the judge's reasons for review.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A user comes to the system with a real underlying need.
> - A model produces a response addressing the literal question.
> - The response is checked for whether it genuinely serves the user's deeper need.
> - A helpfulness score reflects whether the user actually feels served not just answered.

### 4.2 Internal processing

For each test case the judge sees the user message and the stated goal and the response. In pointwise mode it gives a reason and then a 1 to 5 score using a rubric with anchors for each level. In pairwise mode it sees two responses and names the more helpful one. Each pair is judged twice with the order swapped and only a consistent verdict counts as a win. Scores are averaged per test category and a sample is checked by people to confirm the judge agrees with them.

![A user coming to the system with a real underlying need a model producing a response addressing the literal question the response checked for whether it genuinely serves the user's deeper need a helpfulness score reflecting whether the user actually feels served not just answered](../images/helpfulness/1785956443834-753286075.png)

*This flow is exactly the practical process behind checking whether a response genuinely serves a real user's deeper need.*

### 4.3 Data flow

A labelled test set or sampled production conversations flow into the judge. Pointwise scores go to a dashboard per category such as billing or technical issues. Pairwise win rates go into the release decision for a new prompt or model. Low scoring cases and judge reasons go to a review queue and confirmed failures are added back to the test set.

![Why helpfulness matters beyond technical correctness including a technically correct answer being able to still fail to genuinely serve the user's real need setting up Actionability and User Satisfaction both covered next and directly reflecting whether a product actually delivers real value to real users](../images/helpfulness/1785956445750-210908513.png)

*Recognizing these benefits together is exactly why helpfulness is treated as a central user-focused quality dimension.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A real user's underlying goal not just their literal question wording has the model's response judged against that real underlying goal directly. A judge determines whether the response actually serves that deeper need producing a helpfulness score reflecting whether the user genuinely feels served by the answer.

![A real user's underlying goal not just their literal question wording the model's response judged against that real underlying goal directly a judge determining whether the response actually serves that deeper need a helpfulness score reflecting whether the user genuinely feels served by the answer](../images/helpfulness/1785956447437-233167029.png)

*This end-to-end view is exactly how helpfulness measures whether a response genuinely serves a user's real deeper goal.*

### 5.2 Component interaction

- The next lesson covers Actionability which checks whether the user can act on the answer right away.
- Helpfulness is the parent of Actionability and User Satisfaction.
- It builds on Query Relevance from earlier in this module. Relevance checks that the intent is addressed and helpfulness checks that the user's goal is actually served.

### 5.3 Scalability considerations

LLM judges let you score thousands of responses cheaply. Keep humans in the loop by labelling a fixed sample every week and tracking judge agreement. If agreement drops the judge needs a better rubric or a better model.

### 5.4 Where it fits in production

Helpfulness is usually a headline metric for chat and support and copilots. It is tracked next to safety metrics because pushing helpfulness too far can lead to unsafe answers and pushing safety too far causes over-refusal.

---

## 6. Examples

### 6.1 Beginner example

For a task-based request the goal can be written as the steps the user must be able to complete. A simple check confirms the response covers them.

```python
goal_steps = {
    "open the login page": ["login page", "sign in page"],
    "click forgot password": ["forgot password"],
    "use the emailed link": ["email", "link"],
}

responses = {
    "surface": "Passwords must contain at least 8 characters and one number.",
    "helpful": ("Open the login page, click Forgot password, and enter your email. "
                "Use the link we send you within 15 minutes to set a new password."),
}

for name, text in responses.items():
    lowered = text.lower()
    covered = [step for step, cues in goal_steps.items() if any(c in lowered for c in cues)]
    print(f"{name}: {len(covered)}/{len(goal_steps)} goal steps covered")

```

Output:

```text
surface: 0/3 goal steps covered
helpful: 3/3 goal steps covered
```

The surface answer is about passwords and is true but it covers none of the steps the user needs.

### 6.2 Intermediate example

Pairwise judging needs a position swap. The fake judge below has a built-in bias toward the first answer like many real judges. Judging both orders exposes the bias and only consistent verdicts count.

```python
def biased_judge(first, second):
    if "step" in first.lower() and "step" not in second.lower():
        return "first"
    if "step" in second.lower() and "step" not in first.lower():
        return "second"
    return "first"

def pairwise(a, b, judge):
    forward = judge(a, b)
    backward = judge(b, a)
    if forward == "first" and backward == "second":
        return "A"
    if forward == "second" and backward == "first":
        return "B"
    return "tie"

a = "Step 1: restart the router. Step 2: run a speed test on fast.com."
b = "Slow internet can have many causes such as congestion or interference."
c = "Internet speed depends on your plan and the time of day."

print("A vs B:", pairwise(a, b, biased_judge))
print("B vs C:", pairwise(b, c, biased_judge))

```

Output:

```text
A vs B: A
B vs C: tie
```

A wins in both orders so it is a real win. B against C flips with the order so it is recorded as a tie and not as a false win for whichever answer happened to be shown first.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> The broadband team writes a goal for each of its 40 most common issues and runs a pairwise judge between the old prompt and a new one that asks one diagnostic question and gives one test to run. The new prompt wins 72 percent of consistent comparisons. After launch the share of users who open a ticket within an hour falls noticeably.

---

## 7. Code Implementation

### 7.1 Complete implementation

This implementation scores helpfulness pointwise. The judge sees the user's goal and must return JSON with a short reason and a score from 1 to 5. The parser validates both. The original version passed the raw text back and its fake judge always answered No. Here the fake judge checks for a concrete step so the code runs offline and still behaves like a real judge.

```python
import json

RUBRIC = """You judge how helpful an assistant reply is for the user's real goal.
5 = the user can reach the goal with this reply alone
4 = mostly enough, one small gap
3 = partly useful, the user still needs to ask again
2 = on topic but does not move the user toward the goal
1 = unhelpful, wrong, or refuses a safe request
User message: {message}
User goal: {goal}
Reply: {reply}
Return only JSON: {{"reason": "<one sentence>", "score": <1-5>}}"""

def parse(raw):
    data = json.loads(raw)
    score = int(data["score"])
    if not 1 <= score <= 5:
        raise ValueError(f"Score out of range: {score}")
    return score, data["reason"]

def helpfulness(cases, judge):
    results = []
    for case in cases:
        score, reason = parse(judge(RUBRIC.format(**case)))
        results.append({"id": case["id"], "score": score, "reason": reason})
    mean = sum(r["score"] for r in results) / len(results)
    return results, round(mean, 2)

def fake_judge(prompt):
    reply = prompt.split("Reply: ")[1].split("\n")[0].lower()
    if "forgot password" in reply and "link" in reply:
        return json.dumps({"reason": "Gives the exact reset steps.", "score": 5})
    return json.dumps({"reason": "True but does not help reset the password.", "score": 2})

if __name__ == "__main__":
    cases = [
        {"id": 1, "message": "I can't log in", "goal": "Reset the password and log in",
         "reply": "Passwords must contain at least 8 characters."},
        {"id": 2, "message": "I can't log in", "goal": "Reset the password and log in",
         "reply": "Click Forgot password on the login page and open the link we email you."},
    ]
    results, mean = helpfulness(cases, fake_judge)
    for r in results:
        print(r)
    print("Mean helpfulness:", mean)

```

Output:

```text
{'id': 1, 'score': 2, 'reason': 'True but does not help reset the password.'}
{'id': 2, 'score': 5, 'reason': 'Gives the exact reset steps.'}
Mean helpfulness: 3.5
```

To use a real model as the judge pass a function like the one below. It uses the Anthropic Python SDK and any provider works the same way.

```python
import anthropic

client = anthropic.Anthropic()

def claude_judge(prompt):
    message = client.messages.create(
        model="claude-sonnet-4-5",
        max_tokens=300,
        messages=[{"role": "user", "content": prompt}],
    )
    return message.content[0].text

```

### 7.2 Code explanation

- RUBRIC includes the user's goal and an anchor for every score. It also says that refusing a safe request scores 1 so over-refusal is counted as unhelpful.
- Asking for a reason before the score makes judges more consistent and gives reviewers something to read.
- parse rejects bad JSON and out of range scores instead of storing them.
- The surface answer scores 2 and the reset steps score 5 so the mean is 3.5.

### 7.3 Best coding practices

- Write the user's goal for every test case. Without it the judge falls back to judging relevance.
- Use pairwise comparison with an order swap when choosing between two prompts or models.
- Check the judge against 50 or more human labels before trusting it and recheck after any rubric change.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- DeepEval GEval and Ragas AspectCritic let you define a helpfulness criterion and run it as an LLM judged metric.
- promptfoo supports llm-rubric assertions and side by side comparison of prompts or models.
- Public preference data such as Anthropic HH-RLHF and NVIDIA HelpSteer2 shows real examples of how people rate helpfulness.

### 8.2 Frameworks

Evaluation Frameworks from Module 1 of this course usually treat helpfulness as a headline metric next to correctness and safety in one suite.

### 8.3 Tools

Production signals such as ticket creation after a chat or a repeated question within a few minutes help find cases where correct answers were not helpful. Human Evaluation from the RAG course gives the trusted baseline for calibrating the judge.

### 8.4 When to use each

Use pointwise scores to monitor one system over time. Use pairwise win rates to choose between two systems. Use human labels to calibrate both.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Measures what users care about most: whether their problem got solved.
- Catches correct but useless answers that other metrics pass.
- Counts over-refusal as a failure which keeps safety tuning honest.

### 9.2 Drawbacks

- Judging genuine helpfulness is more subjective than checking correctness alone.
- A user's real underlying need can itself be ambiguous or hard to define precisely.

### 9.3 Trade-offs

Helpfulness checking trades some added subjectivity for measuring what ultimately matters most to a real user.

### 9.4 Common mistakes

- Assuming a correct relevant answer must automatically be helpful.
- Judging helpfulness against the literal question wording rather than the user's real underlying goal.

---

## 10. Best Practices

### 10.1 Industry standards

A common practice is to write test cases with explicit user goals and use pairwise judging with order swapping for release decisions. Pointwise rubric scores track production quality and regular human labelling keeps the judge calibrated.

### 10.2 Optimization techniques

Ask the judge for a short reason before the score and keep the rubric anchored. Run cheaper judge models on all cases and a stronger judge only on close calls.

### 10.3 Performance recommendations

Define the real underlying need for each common request type. This one step improves both the judge's consistency and the prompt engineer's understanding of what to fix.

---

## 11. Real Company Usage

### 11.1 OpenAI InstructGPT

In the InstructGPT paper (2022) OpenAI trained models on human preference ratings. Labelers preferred outputs from a 1.3 billion parameter InstructGPT model over the 175 billion parameter GPT-3. It showed that optimising for helpfulness as judged by people matters more than size alone.

### 11.2 Anthropic HHH and HH-RLHF

Anthropic described the goal of an assistant as helpful and honest and harmless in 2021. In 2022 it released the HH-RLHF dataset of human preference comparisons for helpfulness and harmlessness which is still widely used for research.

### 11.3 NVIDIA HelpSteer2

NVIDIA's HelpSteer2 dataset rates responses on helpfulness and correctness and coherence and complexity and verbosity separately. It is used to train reward models that judge helpfulness without confusing it with length.

### 11.4 XSTest

XSTest (Röttger and others 2023) is a test suite of safe prompts that look risky such as asking how to kill a Python process. It measures over-refusal which is a common way safety tuning reduces helpfulness.

### 11.5 Production architecture

A typical setup keeps a goal labelled test set and runs pairwise judging for every prompt or model change. It tracks pointwise helpfulness on sampled production chats with weekly human calibration and an over-refusal test set.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a helpfulness evaluation for a broadband support bot.

### 12.2 Step-by-step implementation

1. Pick 30 common user messages and write the real goal for each one.
2. Add five safe but risky sounding messages to measure over-refusal.
3. Score the current bot with the pointwise rubric judge and read the lowest scoring reasons.
4. Write a new prompt and compare old and new with pairwise judging in both orders.
5. Label 30 responses yourself and check how often the judge agrees with you.

### 12.3 Production-ready approach

In production run the pointwise judge on a daily sample and track the post chat ticket rate as a real world helpfulness signal. Every confirmed failure joins the test set.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are answers that explain the topic in general instead of solving the user's case and safe requests refused because of over-cautious instructions. Another is a judge that rewards long answers.

### 13.2 Debugging techniques

When helpfulness is low but correctness is high read the judge reasons. They usually point to a missing step or a missing question to the user or a generic explanation.

### 13.3 Monitoring

Monitor helpfulness per category and the over-refusal rate and judge human agreement. Re-check after every model upgrade.

### 13.4 Logging

Log the user message and the goal label and the response and the judge reason and score so failures can be reviewed and reused as test cases.

### 13.5 Security

Helpfulness must never override safety. A reply that helps a user do something harmful or gives unauthorised financial or medical advice should score low even if it serves the user's stated goal.

### 13.6 Cost optimization

A helpful first answer avoids follow-up turns and support tickets which usually cost far more than the extra tokens a good answer needs.

---

## 14. Summary

### 14.1 Key takeaways

- Helpfulness checks whether a response moves the user toward their real goal.
- Correct and relevant answers can still be unhelpful and over-refusal is unhelpful too.
- Use goal labelled test cases and anchored rubrics and pairwise judging with order swaps.

### 14.2 Important points to remember

- Calibrate LLM judges against human labels and watch for position and length bias.
- Balance helpfulness with safety.
- The next lesson covers Actionability which checks whether the user can act on the answer right away.

### 14.3 Quick revision

Helpfulness checks whether a response serves the user's real goal and not just the literal question. Measure it with goal labelled cases and calibrated judges and pairwise comparisons. The next lesson covers Actionability which checks whether the user can act on the answer right away.

