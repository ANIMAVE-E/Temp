# Generator-Critic Pattern

*AI Engineer › AI Agent Development › Advanced Agent Design Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-generator-critic-pattern

An earlier lesson showed a model writing a draft and then a critic step improving it. As an architecture this becomes two separate agents with different jobs. The generator writes. The critic reviews against a fixed rubric and returns a list of exact issues. If the critic is the same model with a similar prompt it tends to share the generator's blind spots. It then approves drafts with the same gaps. **The generator critic pattern** works best when the critic is truly independent. It has its own checklist prompt and often a different model and some checks in plain code. The loop stops when the critic finds nothing or the round limit is reached.

![A generator agent writes a draft. A critic agent checks a rubric. It returns a list of exact issues. The generator rewrites. The loop stops when clean or out of rounds](../images/aad-generator-critic-pattern/overview.png)

*Two agents with opposite jobs.*

This lesson covers how to make the critic independent and what a good rubric looks like. It also covers costs and stop rules. A Python example then writes a trek safety notice with a same model critic and with an independent one.

---

## 1. Understanding Generator and Critic

These words describe a writer and reviewer pair.

- **Generator:** The agent that produces the draft.
- **Critic:** The agent that reviews the draft and lists problems.
- **Rubric:** The fixed list of things every draft must have or avoid.
- **Blind spot:** A mistake a model tends to miss in its own work.
- **Independent critic:** A critic with a different prompt or model or code checks.
- **Regression:** A rewrite that loses something the earlier draft had.

> 💡 **Think of It Like This**
> 
> Think of the tourism office in Anantnag preparing trek notices. A writer drafts the notice. Asking the same writer to proofread usually finds little because he reads what he meant to write.
> 
> So the office sends the notice to a mountain rescue volunteer with a printed checklist. Altitude and start time and emergency number and weather and permit. She ticks or crosses each line.
> 
> **The writer is the generator. The volunteer is the independent critic. Her printed checklist is the rubric.**

---

## 2. A Real Story: The Missing Number

Anantnag is a district in south Kashmir. Its springs at Kokernag and Verinag and Achabal are well known and the road to Pahalgam starts there.

### 2.1 The Setup

A trekking association in Anantnag used an agent to write safety notices for routes like Tarsar Marsar. Secretary Bashir Ahmad Wani wanted a notice for each route before the season. Developer Iqra Shah added a review step that asked the same model to check its own draft.

### 2.2 What Went Wrong

The review approved almost every draft on the first pass. Several notices had no emergency number and no line about permits. The model writing them tended to leave those out and the same model reviewing them did not notice.

A group that got lost on a pass did not know which number to call.

![The same model reviewed its draft. It shared the same blind spot. The emergency number was never added. Trekkers got lost with no number](../images/aad-generator-critic-pattern/blind.png)

*A reviewer like the writer missed the same things.*

### 2.3 An Independent Critic

Iqra made the critic a separate agent.

> 💡 **Step by Step**
> 
> - A rubric listed the five items every notice must have.
> - The critic used its own checklist prompt and a different model.
> - Simple items like the number 112 were checked in code.
> - The critic returned a list of missing items and not a score.
> - The generator rewrote with that list and the critic checked again.
> - After three rounds the notice went to a volunteer.

---

## 3. Keeping the Critic Independent

The critic should not think the same way as the writer.

![The generator uses a creative prompt and writes the draft freely. The critic uses a checklist prompt and another model with code checks for exact items](../images/aad-generator-critic-pattern/split.png)

*Different prompts and models for opposite jobs.*

| Way | Why It Helps |
|---|---|
| Separate prompt | The critic looks for problems and not for good points |
| Different model | Fewer shared blind spots |
| Code checks | Exact items like numbers are never missed |
| Fixed rubric | Every draft is judged the same way |
| No draft history | The critic sees only the current draft |

> **Golden Rule**
> 
> Do not let the generator grade its own work with the same prompt. Use a separate critic with a fixed rubric and code checks for exact items.

### 3.1 What Research Says About Self Review

This is not only a hunch. A 2023 study titled *Large Language Models Cannot Self Correct Reasoning Yet* found that asking a model to review its own reasoning without outside feedback often did not help. Sometimes it even turned right answers into wrong ones. Other studies found that models used as judges tend to rate their own outputs higher than outputs from other models. The CRITIC method showed the other side. When the critic checks claims with tools such as search or code execution it can correct errors much more reliably.

The lesson for design is simple. A critic helps most when it brings something the generator did not have. That can be a fixed rubric or a different model or a tool or plain code checks against real data.

### 3.2 A Model Critic With Structured Output

When the critic is a model ask for a list of issues in a fixed shape and not a score or free text. Each issue names one rubric item so the generator knows exactly what to fix. This example uses the Anthropic Python SDK for the critic. If the generator runs on another provider the two agents already differ in model.

```python
from typing import Literal

import anthropic
from pydantic import BaseModel

Item = Literal["altitude", "start time", "emergency number", "weather check", "permit"]


class Issue(BaseModel):
    item: Item
    problem: str


class Review(BaseModel):
    issues: list[Issue]


CRITIC_PROMPT = (
    "You review trek safety notices. You did not write this notice. "
    "Check it against these items only: altitude, start time, emergency number, "
    "weather check, permit. List every item that is missing or wrong. "
    "Return an empty list only if all five are present and correct."
)

client = anthropic.Anthropic()


def review(draft: str) -> list[Issue]:
    message = client.messages.parse(
        model="claude-sonnet-4-5",
        max_tokens=1024,
        system=CRITIC_PROMPT,
        messages=[{"role": "user", "content": draft}],
        output_format=Review,
    )
    return message.parsed_output.issues


if __name__ == "__main__":
    for issue in review("Tarsar Marsar trek notice. Start before 7 AM."):
        print(issue.item, "-", issue.problem)
```

It needs an `ANTHROPIC_API_KEY`. Swap the model name for one your account offers. `messages.parse` checks the reply against the `Review` class and `parsed_output` returns it as Python objects. The `Literal` type stops the critic from inventing items that are not in the rubric. Keep exact checks such as the number 112 in plain code as well. A model critic can still miss them.

---

## 4. Writing the Rubric

The rubric is the heart of the critic.

- **Concrete items:** Emergency number 112 and not clear safety advice.
- **Checkable:** Each item can be marked present or missing.
- **Short:** Five to ten items the critic can hold at once.
- **Whole draft:** Check every round so rewrites do not drop old items.
- **Updated from failures:** Add an item each time something slips through.

---

## 5. Cost and Stop Rules

Each round costs a generator call and a critic call.

| Rule | Purpose |
|---|---|
| Stop when no issues | Avoid extra rounds |
| Round limit of two or three | Cap cost and time |
| Escalate after the limit | A person finishes the draft |
| Cheap critic for code checks | Save the model for judgment items |

---

## 6. Generator and Critic in Python

This example writes a safety notice for the Tarsar Marsar trek. The generator leaves out the emergency number and permit line at first. On a rewrite it also drops the altitude line. One critic stands in for the same model and shares the blind spot for number and permit. The other is an independent checklist critic that checks all five items every round.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. The generator and critics are scripted stand ins for model agents.

```python
RUBRIC = {
    "altitude": ["4,000 m", "altitude"],
    "start time": ["start before"],
    "emergency number": ["112"],
    "weather check": ["weather"],
    "permit": ["permit"],
}

PARTS = {
    "altitude": "The route climbs to about 4,000 m so rest a day in Pahalgam for altitude.",
    "start time": "Start before 7 AM to cross the pass by noon.",
    "emergency number": "In an emergency call 112.",
    "weather check": "Check the weather at the base camp before leaving.",
    "permit": "Carry your trek permit and photo ID.",
}


class Generator:
    def __init__(self):
        self.calls = 0

    def write(self, trek, feedback):
        self.calls += 1
        have = ["start time", "weather check"]
        if self.calls == 1:
            have.append("altitude")
        for item in feedback:
            if item not in have:
                have.append(item)
        body = " ".join(PARTS[k] for k in PARTS if k in have)
        return f"{trek} trek notice. {body}"


def same_model_critic(text):
    shared_blind_spots = {"emergency number", "permit"}
    issues = []
    for item, words in RUBRIC.items():
        if item in shared_blind_spots:
            continue
        if not any(w.lower() in text.lower() for w in words):
            issues.append(item)
    return issues


def rubric_critic(text):
    return [item for item, words in RUBRIC.items() if not any(w.lower() in text.lower() for w in words)]


def loop(critic, max_rounds=3):
    gen = Generator()
    feedback = []
    for rnd in range(1, max_rounds + 1):
        draft = gen.write("Tarsar Marsar", feedback)
        issues = critic(draft)
        print(f"  round {rnd}: critic issues {issues or 'none'}")
        if not issues:
            break
        feedback = feedback + issues
    missing = rubric_critic(draft)
    return draft, missing, gen.calls


def main():
    print("Critic is the same model with the same prompt")
    draft, missing, calls = loop(same_model_critic)
    print(f"  generator calls {calls}  really missing {missing}")
    print()
    print("Critic is a separate agent with a checklist")
    draft, missing, calls = loop(rubric_critic)
    print(f"  generator calls {calls}  really missing {missing or 'nothing'}")
    print()
    print("Final notice:")
    print(" ", draft)


main()
```

### 6.2 What You Will See

Save the file as generator_critic.py and run `python generator_critic.py`.

```text
Critic is the same model with the same prompt
  round 1: critic issues none
  generator calls 1  really missing ['emergency number', 'permit']

Critic is a separate agent with a checklist
  round 1: critic issues ['emergency number', 'permit']
  round 2: critic issues ['altitude']
  round 3: critic issues none
  generator calls 3  really missing nothing

Final notice:
  Tarsar Marsar trek notice. The route climbs to about 4,000 m so rest a day in Pahalgam for altitude. Start before 7 AM to cross the pass by noon. In an emergency call 112. Check the weather at the base camp before leaving. Carry your trek permit and photo ID.
```

### 6.3 How the Code Works

1. **RUBRIC.** Five items with the words that show each one is present.
2. **Generator.write.** Builds a notice and adds items named in the feedback.
3. **same_model_critic.** Skips the items the generator also tends to miss.
4. **rubric_critic.** Checks every item in plain code.
5. **loop.** Runs up to three rounds and reports what is really missing.

Look at the same model critic. It found no issues in round one and the notice went out without the emergency number or permit. The independent critic caught both in round one. In round two it caught that the rewrite had dropped the altitude line. By round three the notice had all five items.

### 6.4 Try These Changes Yourself

1. Set the round limit to 2 and see what is still missing.
2. Add a rubric item for carrying two litres of water.
3. Make the critic return a score instead of a list and see what is lost.

---

## 7. Common Mistakes

These mistakes turn the critic into a rubber stamp.

### 7.1 Mistakes Teams Make

- Same model and same prompt for writer and critic.
- A critic that gives a score instead of exact issues.
- Vague rubric items that cannot be checked.
- Checking only the changed part so regressions slip through.
- No round limit.
- Using a model for checks plain code could make.

> **Golden Rule**
> 
> Recheck the whole draft every round. Rewrites often fix one problem and quietly drop something that was right before.

---

## 8. Interview Questions

These questions check whether you understand the generator critic pattern.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What does the critic return? | The precise problems found against a rubric. |
| Why can self review fail? | The same model shares the same blind spots. |
| How do you make the critic independent? | A separate prompt and model and code checks. |
| What is a regression in this loop? | A rewrite that drops something that was right. |
| When does the loop stop? | No issues or the round limit is reached. |
| What makes a good rubric item? | It can be marked present or missing. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Split writing and reviewing into two agents.
- Keep the critic separate from the writer.
- Use a fixed checkable rubric.
- Recheck the whole draft each round.
- Stop on clean or at the limit.

### 9.2 What Comes Next

Some outputs can be scored and improved toward a target. The next lesson **Evaluator-Optimizer Pattern** covers loops driven by a measured score.

