# Defining Agent Goals

*AI Engineer › AI Agent Development › Building AI Agents from Scratch* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-defining-agent-goals

Every agent run starts with a goal. People often write that goal the way they would speak to a colleague. Sort out the timetable. Handle this complaint. A colleague fills the gaps with common sense and asks when unsure. An agent fills the gaps with guesses. The quality of an agent's work can never be better than the goal it was given.

![A good goal has five parts. The objective and the done when tests and the constraints shown in red and the limits and the output](../images/aad-defining-agent-goals/overview.png)

*Five parts turn a wish into a goal an agent can work towards and check.*

In this lesson you will learn to write goals with these five parts and see how a clear goal lets the agent check its own work.

---

## 1. Understanding Agent Goals

A goal tells the agent what to achieve. A good goal also tells it how to know when it has succeeded.

### 1.1 What Is an Agent Goal?

An agent goal is the outcome the agent must produce along with the rules it must follow on the way. It is more than a prompt. Parts of it are checked by code so the agent cannot simply claim it is done.

### 1.2 Why Vague Goals Fail

A vague goal leaves three things open. What counts as finished. What the agent must avoid. What it should hand back. The model will choose an answer for each of these on its own and its choice may not match yours.

> 💡 **Think of It Like This**
> 
> Think of getting into an auto rickshaw near Patna Junction and saying take me somewhere nice. The driver will take you somewhere. It may be far and it may be expensive and it may not be where you wanted to go.
> 
> Now say Gandhi Maidan gate 2 please. I need to be there before 5 PM. Avoid Ashok Rajpath because of the traffic. Keep it under ₹150. The driver knows the destination and the deadline and the road to avoid and the budget.
> 
> **Somewhere nice is a vague goal. The second instruction has an objective and a done test and a constraint and a limit. Agents need goals like the second one.**

---

## 2. A Real Story: The Timetable That Went Out on Sunday

Coaching institutes change their timetables every week. That makes them a tempting job for an agent.

### 2.1 The Setup

A coaching institute in Patna prepares students for bank exams. Its director types one line to the new scheduling agent. Sort out the batch timetable for next week. The batch needs three Quant classes and two Reasoning classes and two English classes.

### 2.2 What Went Wrong

The agent produced a timetable in one attempt and sent it to all 312 students. Two English classes landed on Sunday when the institute is closed. Quant was put on a Tuesday and Reasoning on a Friday when those teachers do not come in. The office spent the next morning sending corrections.

### 2.3 The Rewritten Goal

The director and the tech team rewrote the goal with five parts. The objective is to draft next week's timetable. It is done when each subject gets the classes it needs. It must avoid Sunday and use only days when the teacher is in and allow at most two classes a day. It may try three times. The output is a draft for the director to approve.

![Comparison of a vague goal that sent a timetable with Sunday classes to every student against a five part goal that caught the problems and held a valid draft for approval](../images/aad-defining-agent-goals/goal-compare.png)

*The same planner with two different goals. The clear goal caught every problem before students saw it.*

> 💡 **Step by Step**
> 
> - The planner makes a first draft. It looks complete.
> - Code runs the constraint checks. It finds classes on Sunday and three teacher problems. Quant is on Tuesday and Reasoning is on Friday and English is on Sunday when those teachers are off.
> - These problems go back to the planner as feedback.
> - The planner makes a second draft using only teacher days and never Sunday.
> - Every constraint passes and the done test confirms each subject has enough classes.
> - The output rule says draft so the agent waits for the director instead of messaging students.

---

## 3. The Five Parts of a Good Goal

Use this checklist every time you give an agent a goal. Each part answers one question the agent would otherwise guess.

| Part | Question It Answers | Timetable Example |
|---|---|---|
| Objective | What outcome is wanted? | Draft next week's timetable for the bank exam batch |
| Done when | How do we know it is finished? | Every subject has its required classes |
| Constraints | What must never happen? | No Sunday and only teacher days and at most two a day |
| Limits | How much effort is allowed? | Three attempts at most |
| Output | What should be handed back? | A draft for the director and not a message to students |

> **Golden Rule**
> 
> Write the done test before the agent starts. If you cannot say how to check that the job is finished the agent cannot either.

---

## 4. Making the Goal Checkable

A goal becomes powerful when parts of it run as code. The agent can then test its own work and fix it before anyone sees a mistake.

![A draft plan is checked for broken rules and then for passing done tests. Any problem is fed back to the planner and when both pass the draft is handed back for approval](../images/aad-defining-agent-goals/goal-loop.png)

*Rules first and done tests second. Problems go back to the planner until both pass.*

Three habits make this work well.

- **Write tests and not wishes:** Three Quant classes can be counted. A nice timetable cannot.
- **Check rules in code:** The model is told the rules in the prompt but code makes sure they hold.
- **Return problems as plain words:** Messages such as Quant teacher is off on Tue help the planner fix the exact issue.

---

## 5. Build Goal Checks in Python

Here is the timetable agent with a goal object. Constraints and done tests are plain functions that return a list of problems. A simple planner stands in for the model and uses the feedback on its second attempt.

### 5.1 The Full Code

```python
from dataclasses import dataclass, field

DAYS = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
TEACHER_DAYS = {"Quant": ["Mon", "Wed", "Fri"], "Reasoning": ["Tue", "Thu", "Sat"], "English": ["Mon", "Tue", "Sat"]}
NEEDED = {"Quant": 3, "Reasoning": 2, "English": 2}
FIRST_DRAFT = [("Mon", "Quant"), ("Tue", "Quant"), ("Wed", "Quant"), ("Thu", "Reasoning"),
               ("Fri", "Reasoning"), ("Sun", "English"), ("Sun", "English")]


@dataclass
class Goal:
    objective: str
    done_when: list = field(default_factory=list)
    constraints: list = field(default_factory=list)
    output: str = "send to students"
    max_attempts: int = 3


def every_subject_covered(draft):
    counts = {s: sum(1 for _, subject in draft if subject == s) for s in NEEDED}
    short = [s for s, n in NEEDED.items() if counts[s] < n]
    return [f"{s} needs {NEEDED[s]} classes" for s in short]


def no_sunday(draft):
    return ["class on Sunday"] if any(day == "Sun" for day, _ in draft) else []


def teacher_available(draft):
    found = [f"{subject} teacher is off on {day}" for day, subject in draft if day not in TEACHER_DAYS[subject]]
    return list(dict.fromkeys(found))


def at_most_two_a_day(draft):
    return [f"more than two classes on {d}" for d in DAYS if sum(1 for day, _ in draft if day == d) > 2]


def plan(feedback):
    if not feedback:
        return list(FIRST_DRAFT)
    draft, load = [], {d: 0 for d in DAYS}
    for subject, count in NEEDED.items():
        for day in TEACHER_DAYS[subject]:
            if count and load[day] < 2 and day != "Sun":
                draft.append((day, subject))
                load[day] += 1
                count -= 1
    return draft


def run(goal):
    feedback = []
    for attempt in range(1, goal.max_attempts + 1):
        draft = plan(feedback)
        problems = [p for check in goal.constraints + goal.done_when for p in check(draft)]
        shown = " ".join(f"{d}:{s}" for d, s in sorted(draft, key=lambda x: DAYS.index(x[0])))
        print(f"  attempt {attempt}: {shown}")
        if problems:
            print(f"    problems: {'; '.join(problems)}")
            feedback = problems
            continue
        if goal.output == "send to students":
            return "Timetable sent to all 312 students."
        return "Draft ready and waiting for the director's approval."
    return "Could not meet the goal. Asking the director for help."


if __name__ == "__main__":
    vague = Goal(objective="Sort out the batch timetable for next week")
    clear = Goal(
        objective="Draft next week's timetable for the bank exam batch",
        done_when=[every_subject_covered],
        constraints=[no_sunday, teacher_available, at_most_two_a_day],
        output="draft for approval",
    )
    print("Vague goal:")
    print("Agent:", run(vague))
    print()
    print("Clear goal:")
    print("Agent:", run(clear))
```

### 5.2 What You Will See

Save the file as `timetable_goal.py` and run `python timetable_goal.py`.

```text
Vague goal:
  attempt 1: Mon:Quant Tue:Quant Wed:Quant Thu:Reasoning Fri:Reasoning Sun:English Sun:English
Agent: Timetable sent to all 312 students.

Clear goal:
  attempt 1: Mon:Quant Tue:Quant Wed:Quant Thu:Reasoning Fri:Reasoning Sun:English Sun:English
    problems: class on Sunday; Quant teacher is off on Tue; Reasoning teacher is off on Fri; English teacher is off on Sun
  attempt 2: Mon:Quant Mon:English Tue:Reasoning Tue:English Wed:Quant Thu:Reasoning Fri:Quant
Agent: Draft ready and waiting for the director's approval.
```

### 5.3 How the Code Works

1. **Goal.** Holds the objective and the two lists of checks and the output rule and the attempt limit.
2. **The check functions.** Each takes a draft and returns a list of problems in plain words. An empty list means it passed.
3. **plan.** Stands in for the model. The first draft ignores the rules and the second uses the feedback.
4. **run.** Drafts and checks and feeds problems back. It obeys the output rule at the end.
5. **The vague goal.** Has no checks at all so the first draft goes straight to the students.

### 5.4 Try These Changes Yourself

1. Remove `no_sunday` from the clear goal and see which problems are still caught.
2. Raise the Quant classes to five and watch the agent fail to fit them and ask the director for help.
3. Add a constraint that no subject repeats on the same day.

---

## 6. Common Mistakes

Most goal mistakes come from writing for a person and not for a program.

### 6.1 Mistakes Teams Make

- Giving one line goals with no test for when the job is done.
- Listing rules only in the prompt and never checking them in code.
- Letting the agent send or publish when a draft for review was wanted.
- Mixing must have rules with nice to have wishes in one list.
- Setting no limit on attempts so a goal that cannot be met runs for ever.

> **Golden Rule**
> 
> Ask for a draft first whenever the output reaches many people. Let a human approve it until the agent has earned trust.

---

## 7. Interview Questions

Goal design questions check whether you think about how agents know they are finished.

### 7.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What are the parts of a good agent goal? | An objective with done tests plus constraints and limits and an output. |
| Why should done tests run as code? | So the agent cannot just claim success and must actually meet the test. |
| What is the difference between a constraint and a done test? | A constraint must never be broken. A done test must pass before the agent stops. |
| Why return problems in plain words? | So the model can read them and fix the exact issue on the next try. |
| When should the output be a draft? | When the result reaches many people or is hard to undo. |

---

## 8. Quick Revision

Here is the lesson in a few lines.

### 8.1 Points to Remember

- A vague goal makes the agent guess what you want.
- Good goals have an objective and done tests and constraints and limits and an output.
- Run constraints and done tests as code.
- Feed problems back to the planner in plain words.
- Limit the number of attempts.
- Ask for a draft when many people will see the result.

### 8.2 What Comes Next

Goals and drafts and attempts all need somewhere to live while the agent works. In the next lesson **Managing Agent State** you will design that state and keep it clean.

