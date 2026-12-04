# Prompt Optimization

*AI Engineer › AI Agent Development › Agent Learning and Adaptation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-prompt-optimization

The prompt is the easiest part of an agent to change. That is also why it changes badly. Someone reads one complaint and adds a line and the complaint goes away. Nobody checks the hundred other answers that the new line quietly made worse. **Prompt optimization** treats the prompt like code that must pass tests. Teams keep a set of test cases with checks for each answer. They write several prompt variants and score each one on the cases. The best variant is confirmed on a separate set it was not tuned on before it ships. The search can be done by hand or by a program that tries many mixes of instructions.

![Collect test cases. Write prompt variants. Score them on the dev cases. Confirm on the held out cases. Ship the winner](../images/aad-prompt-optimization/overview.png)

*Change prompts with numbers and not by feel.*

This lesson covers how to set up prompt tests and how to search for better prompts. It also covers overfitting to the test cases. A Python example then searches every mix of five instructions for a safari booking helper.

---

## 1. Understanding Prompt Optimization

These words describe improving prompts with care.

- **Prompt variant:** One version of the prompt being tested.
- **Test case:** An input with checks the answer must pass.
- **Dev set:** Cases used to compare and choose prompts.
- **Held out set:** Cases kept aside to confirm the final choice.
- **Overfitting:** A prompt that suits the dev set but fails new cases.
- **Automatic search:** A program that writes or combines prompts and scores them.

> 💡 **Think of It Like This**
> 
> Think of a tea estate guide in Golaghat who trains new guides with a printed script. A visitor once complained that a guide talked on and on. The manager cut the script in half overnight.
> 
> Next week guides forgot to mention the entry fee and the closed months. A wiser manager would have tried two or three scripts on mock visits first and then on a fresh group.
> 
> **The script is the prompt. Mock visits are the dev cases. The fresh group plays the role of cases kept aside.**

---

## 2. A Real Story: The Short Answers

Golaghat is a district in upper Assam. Part of Kaziranga National Park lies in it along with tea estates and the Numaligarh refinery.

### 2.1 The Setup

A group of safari operators in Golaghat ran an agent that answered booking questions from tourists. Owner Pranjal Bora wanted fewer wrong bookings. Developer Nilakshi Saikia edited the prompt whenever someone complained.

### 2.2 What Went Wrong

A guest said the replies were too wordy. Nilakshi added a line asking for two short sentences and a line about fees. Long questions now lost their route details. Nobody tested the change and the agent still forgot to say the park closes in the monsoon.

Guests turned up in June to a closed park and the complaints doubled.

![One guest complained. The prompt was edited by feel. Other answers broke quietly. There were more complaints than before](../images/aad-prompt-optimization/feel.png)

*A fix for one case broke many.*

### 2.3 Testing Prompts

Nilakshi set up a small testing routine.

> 💡 **Step by Step**
> 
> - She wrote 80 real questions with what each answer must contain.
> - Half became the dev set and half were kept aside.
> - Each instruction line became a snippet that could be switched on or off.
> - A script scored every mix of snippets on the dev cases.
> - The best mix was checked once on the held out half.
> - Every new complaint was turned into one more test.

---

## 3. Keeping Sets Apart

Separate sets stop you fooling yourself.

![Dev cases pick the best prompt. Held out cases check it really works. New failures are added to the case list](../images/aad-prompt-optimization/split.png)

*Tune on one set and confirm on another.*

| Set | Used For | How Often |
|---|---|---|
| Dev | Comparing prompt variants | Every change |
| Held out | Confirming the winner | Rarely |
| Production samples | Finding new failure cases | Every week |

> **Golden Rule**
> 
> Do not tune on the held out cases. Once you look at it to make choices it stops telling you how the prompt does on new cases.

---

## 4. Ways to Search

Prompt search ranges from careful hand edits to programs.

| Method | How It Works |
|---|---|
| Hand edits with tests | Change one thing and rerun the cases |
| Snippet mixing | Try combinations of instruction lines |
| Example selection | Pick which examples go into the prompt |
| Model written variants | Ask a model to rewrite the prompt from failures |

The last two methods have well known tools and papers behind them. **DSPy** is an open source library whose optimizers pick few shot examples and rewrite instructions against a metric you define. Research methods such as Automatic Prompt Engineer and OPRO ask a model to propose new prompts from the scores and failures of earlier ones. They all need the same thing this lesson builds by hand. That is a fixed set of cases and a score for each answer.

---

## 5. What to Watch For

Optimization has its own traps.

- **Small sets:** With forty cases one case is 2.5 points. A gap of 5 points between two prompts is only two cases and can be pure chance.
- **Noisy models:** Run each case more than once when scores are close.
- **Cost and length:** A longer prompt costs tokens on every call.
- **Model changes:** A prompt tuned for one model may suit another poorly.
- **Hidden goals:** Checks miss tone or safety unless you add them.

---

## 6. Prompt Optimization in Python

This example uses a scripted model whose answers depend on which instruction snippets are in the prompt. There are five snippets about fees and brevity and closed months and missing dates and politeness. The model slips now and then to act like a real one. Each test case lists what the answer must contain. The baseline and a quick fix by feel are scored first. Then every mix of snippets is scored on the dev set and the winner is checked on cases it never saw.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. String seeds keep the slips the same on every run.

```python
import itertools
import random

SNIPPETS = {
    "fees": "Always state the entry and jeep fee.",
    "brief": "Answer in two short sentences.",
    "dates": "Say the park is closed from May to October.",
    "ask": "If the date is missing ask for it.",
    "polite": "Be warm and thank the guest.",
}


def model(prompt, case):
    parts = []
    if "brief" in prompt and len(case["needs"]) > 2:
        needs = case["needs"][:2]
    else:
        needs = case["needs"]
    for need in needs:
        if need == "fee" and "fees" in prompt:
            parts.append("fee")
        if need == "closed" and "dates" in prompt:
            parts.append("closed")
        if need == "ask date" and "ask" in prompt:
            parts.append("ask date")
        if need == "route":
            parts.append("route")
    if "polite" in prompt:
        parts.append("thanks")
    slip = random.Random(f"{'+'.join(prompt)}-{case['id']}")
    if parts and slip.random() < 0.08:
        parts.pop(slip.randrange(len(parts)))
    return parts


def passes(prompt, case):
    out = model(prompt, case)
    return all(n in out for n in case["needs"])


def make_cases(seed, n):
    rng = random.Random(seed)
    pool = ["fee", "closed", "ask date", "route"]
    cases = []
    for _ in range(n):
        k = rng.choice([1, 2, 2, 3])
        cases.append({"id": f"{seed}-{len(cases)}", "needs": rng.sample(pool, k)})
    return cases


def score(prompt, cases):
    return sum(passes(prompt, c) for c in cases) / len(cases)


def main():
    dev = make_cases(1, 40)
    test = make_cases(2, 40)
    base = ("polite",)
    gut = ("polite", "brief", "fees")
    print(f"{'prompt':<34} dev    test")
    for name, p in (("baseline", base), ("quick fix by feel", gut)):
        print(f"{name + ' ' + '+'.join(p):<34} {score(p, dev):>4.0%}  {score(p, test):>4.0%}")
    print()
    print("Search every mix of snippets on the dev set")
    best = None
    tried = 0
    for r in range(1, len(SNIPPETS) + 1):
        for combo in itertools.combinations(SNIPPETS, r):
            tried += 1
            s = score(combo, dev)
            if best is None or s > best[0] or (s == best[0] and len(combo) < len(best[1])):
                best = (s, combo)
    print(f"  tried {tried} prompts")
    s, combo = best
    print(f"  best {'+'.join(combo)}  dev {s:.0%}  test {score(combo, test):.0%}")
    print()
    print("Final prompt")
    for key in combo:
        print("  " + SNIPPETS[key])


main()
```

### 6.2 What You Will See

Save the file as prompt_optimization.py and run `python prompt_optimization.py`.

```text
prompt                             dev    test
baseline polite                     12%    0%
quick fix by feel polite+brief+fees  20%   22%

Search every mix of snippets on the dev set
  tried 31 prompts
  best fees+dates+ask  dev 98%  test 92%

Final prompt
  Always state the entry and jeep fee.
  Say the park is closed from May to October.
  If the date is missing ask for it.
```

### 6.3 How the Code Works

1. **SNIPPETS.** The instruction lines that can be switched on.
2. **model.** Builds an answer from the snippets and sometimes drops a part.
3. **passes.** Checks that every needed part is in the answer.
4. **make_cases.** Builds the dev and held out cases with different seeds.
5. **main.** Scores the baseline and the quick fix and searches all 31 mixes.

Look at the quick fix by feel. It only reached about 20 percent because the brief line cut needed parts. The search found that fees and closed months and asking for the date mattered most. That mix scored 98 percent on dev and 92 percent on the held out cases. The small drop is normal and shows why the held out check matters. The politeness line added nothing to the checks so it was left out.

### 6.4 Try These Changes Yourself

1. Add a check that every answer thanks the guest and search again.
2. Shrink the dev set to 10 cases and compare dev and held out scores.
3. Count the words in each prompt and break ties by the shorter one.

---

## 7. Common Mistakes

These mistakes make prompt changes risky.

### 7.1 Mistakes Teams Make

- Editing prompts after each complaint with no tests.
- Tuning and confirming on the same cases.
- Too few cases to tell variants apart.
- Ignoring the token cost of longer prompts.
- Not saving which prompt version is live.
- Not adding new failures to the cases.

> **Golden Rule**
> 
> Turn every complaint into a test case before changing the prompt. Then you can prove the fix works and that nothing else broke.

---

## 8. Interview Questions

These questions check whether you understand prompt optimization.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a prompt variant? | One version of the prompt under test. |
| Why keep a held out set? | To confirm the winner on cases it was not tuned on. |
| What is overfitting a prompt? | It suits the dev cases but fails new ones. |
| Name an automatic search method. | Trying combinations of instruction snippets. |
| Why run cases more than once? | Model output varies between runs. |
| What should happen to a new complaint? | It becomes a new test case. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Treat prompts like code with tests.
- Score variants on the dev cases.
- Confirm the winner on held out cases.
- Watch cost and model changes.
- Grow the cases from real failures.

### 9.2 What Comes Next

Scores on tasks are only part of the story. The next lesson **Agent Behavior Evaluation** covers judging how an agent acts and not only what it answers.

