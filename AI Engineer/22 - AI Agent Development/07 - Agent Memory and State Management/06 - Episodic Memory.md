# Episodic Memory

*AI Engineer › AI Agent Development › Agent Memory and State Management* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-episodic-memory

Experienced people solve problems faster because they remember what happened last time. A senior engineer hears an error code and says we saw this in March and it was the cable. A new engineer has only the manual and works through it from the top. The difference is a store of past events with what was tried and what worked. An agent can keep the same kind of store. Memory of particular past events is called episodic memory.

![A new situation leads the agent to recall similar past episodes from the episode store. It plans with what worked and what failed. It then acts and records the new episode which goes back into the store](../images/aad-episodic-memory/overview.png)

*Recall similar past episodes before acting. Record the new one after.*

This lesson explains what an episode should hold and how to recall the right ones for a new situation. You will see why failed attempts are as useful as successful ones. You will also see how episodes differ from plain facts. At the end you will build a repair helpdesk agent in Python that recalls past repairs and saves its own.

---

## 1. Understanding Episodic Memory

These words describe memory of past events.

- **Episodic memory:** Records of specific past events with when and where they happened and how they ended.
- **Episode:** One such record. A repair or a support case or a past run of the agent.
- **Outcome:** How the episode ended. Fixed in 40 minutes or escalated to the vendor.
- **Similarity:** How closely a past episode matches the current situation.
- **Recall:** Finding the most similar past episodes and bringing them into the context.
- **Case based reasoning:** Solving a new problem by adapting the solution of a similar old one.

> 💡 **Think of It Like This**
> 
> Think of a cricket captain before a match at a ground in Rourkela. He remembers the last two matches there in November. Both times the ball swung in the first hour and the side that bowled first won. He also remembers a match in April when the pitch was dry and that plan failed.
> 
> He does not treat all three the same. The November matches are closer to today so they count for more. He bowls first.
> 
> **Each past match is an episode. Swing in the first hour is part of its situation and the result is its outcome. Weighing November over April is similarity. Choosing to bowl first because of them is case based reasoning.**

---

## 2. A Real Story: The Machine That Waited Three Hours

A dialysis machine that stops in the morning shift delays patients who cannot simply come back another day.

### 2.1 The Setup

A hospital in Rourkela runs a dialysis unit with twelve machines. A helpdesk agent guides the biomedical engineers when a machine shows an error. At 7:10 AM one November morning the DX-200 machine in bay 3 showed error E-47 with a low conductivity alarm at start. The engineer on duty Pradeep Sahu had joined only a month earlier.

### 2.2 What Went Wrong

The agent knew only the manual. It told Pradeep to reboot the machine and then recalibrate the sensors and then replace the inlet filter. Then it asked him to check the water supply. The fifth step was to replace the conductivity sensor cable and that fixed it. It took 190 minutes and three patients had their sessions moved to the evening. The same fault on the same model had been fixed in March and again in September. Both times the cable was the answer and both times a reboot had failed first. Nobody had recorded those repairs where the agent could see them.

### 2.3 Recording and Recalling Episodes

The team began saving every repair as an episode. Now the agent recalls the closest past episodes before it suggests a single step.

![The helpdesk agent recalls past episodes for DX-200 and E-47 and finds March and September repairs where a reboot failed and the sensor cable fixed it. It asks for the cable to be replaced first and the self test passes. It saves a new episode and replies that bay 3 is back after 40 minutes](../images/aad-episodic-memory/repair-run.png)

*The agent recalled two matching repairs and started with the fix that had worked. It then saved the new repair.*

> 💡 **Step by Step**
> 
> - The incident comes in with the machine model and the error code and the symptoms.
> - It scores every past repair by model and error and shared symptoms and how recent it is.
> - The March and September repairs score highest. A July repair had the same code on a different model and scores lower.
> - Both close matches say the cable fixed it. Both say a reboot did not help.
> - The plan starts with the cable and moves the reboot and water check to the end.
> - The cable fixes it in 40 minutes. A new episode is saved with the fix and the time taken.

---

## 3. What an Episode Holds

An episode is useful only if it records enough of the situation to compare and enough of the result to learn from.

| Field | What It Holds | Example From the Hospital |
|---|---|---|
| When | Date and time | 12 March at 7:30 AM |
| Situation | What made this case what it was | Model DX-200 with error E-47 and low conductivity |
| Actions tried | Each step in order | Reboot and then sensor cable |
| Result of each action | Worked or failed | Reboot failed. Cable worked |
| Outcome | How it ended and how long it took | Fixed in 55 minutes |
| Link | Where the full record lives | Work order 4412 |

Failed actions are easy to leave out and they are among the most useful fields. Knowing that a reboot did not help twice saves fifteen minutes the third time.

> **Golden Rule**
> 
> Record what failed as carefully as what worked. A failed step that is not written down will be tried again.

---

## 4. Recalling the Right Episodes

A year of repairs can hold thousands of episodes. Only the few most like today's case should reach the model.

![An incident on DX-200 with E-47 scores every past episode. The 12 March repair scores 8 and the 5 September repair scores 7 and both are recalled. A July repair on another model scores 5 and a repair from last November with a different error scores 4 and neither is recalled](../images/aad-episodic-memory/recall.png)

*Every past episode gets a score. Only the close matches are recalled.*

- **Match the hard fields first:** Same model and same error code count for the most.
- **Add shared details:** Each shared symptom adds a little to the score.
- **Prefer recent episodes:** A fix from last month is more likely to apply than one from three years ago.
- **Set a minimum score:** Recall nothing rather than recall a poor match that misleads the model.
- **Recall a few and not one:** Two or three episodes show whether a fix is reliable or a lucky one off.

This kind of scoring is not just a toy. The 2023 Generative Agents paper from Stanford and Google gave simulated characters a memory stream of past events. It recalled memories by adding up three scores. Recency favoured recent events. Importance favoured events the model had rated as significant. Relevance measured how close an event was in meaning to the current situation. The Reflexion paper from the same year took a different angle. After a failed attempt the agent wrote a short note on what went wrong and read those notes on its next try. That is the same idea as recording failed steps in each repair episode.

Large stores often add search by meaning on the situation text. The scoring idea stays the same. **Memory Storage and Retrieval** covers how to combine both.

---

## 5. Episodes Versus Facts

Episodes and facts both live in long-term memory. They answer different questions.

| Point | Episodic Memory | Semantic Memory |
|---|---|---|
| What it records | What happened in one case | What is generally true |
| Example | On 12 March the cable fixed E-47 on DX-200 | On DX-200 error E-47 usually means a worn sensor cable |
| Has a date | Always | Usually not |
| How it grows | One record per event | Updated as patterns become clear |
| Best for | Showing what was tried and how it went | Quick answers without reading old cases |

Facts are often built from episodes. After three repairs with the same fix the team can write a general fact. The CoALA paper of 2023 which is a common reference for agent design uses the same split. It calls memory of past experiences episodic and memory of general knowledge semantic and adds procedural memory for skills and code. **Semantic Memory** covers how facts are built and how to keep them honest.

---

## 6. Build Episodic Memory in Python

This example handles the bay 3 incident twice. The first run follows the manual. The second recalls past repairs and plans from them before saving the new one.

### 6.1 The Full Code

```python
from datetime import date

MANUAL = [
    ("reboot the machine", 15),
    ("recalibrate the sensors", 60),
    ("replace the inlet filter", 45),
    ("check the RO water supply", 30),
    ("replace the conductivity sensor cable", 40),
]
MINUTES = dict(MANUAL)

EPISODES = [
    {"when": date(2025, 3, 12), "model": "DX-200", "error": "E-47", "symptoms": {"alarm at start", "low conductivity"},
     "tried": [("reboot the machine", False), ("replace the conductivity sensor cable", True)]},
    {"when": date(2025, 7, 2), "model": "DX-300", "error": "E-47", "symptoms": {"alarm mid session", "low conductivity"},
     "tried": [("check the RO water supply", True)]},
    {"when": date(2024, 11, 20), "model": "DX-200", "error": "E-12", "symptoms": {"alarm at start"},
     "tried": [("replace the inlet filter", True)]},
    {"when": date(2025, 9, 5), "model": "DX-200", "error": "E-47", "symptoms": {"alarm mid session"},
     "tried": [("reboot the machine", False), ("check the RO water supply", False), ("replace the conductivity sensor cable", True)]},
]

INCIDENT = {"when": date(2025, 11, 21), "model": "DX-200", "error": "E-47", "symptoms": {"alarm at start", "low conductivity"}}
FIX = "replace the conductivity sensor cable"


def score(ep, now):
    s = 0
    s += 3 if ep["model"] == INCIDENT["model"] else 0
    s += 3 if ep["error"] == INCIDENT["error"] else 0
    s += len(ep["symptoms"] & INCIDENT["symptoms"])
    s += 1 if (now - ep["when"]).days < 180 else 0
    return s


def recall(episodes, now, k=2):
    ranked = sorted(episodes, key=lambda ep: score(ep, now), reverse=True)
    return [ep for ep in ranked[:k] if score(ep, now) >= 6]


def plan_from(episodes):
    worked, failed = [], set()
    for ep in episodes:
        for action, ok in ep["tried"]:
            if ok and action not in worked:
                worked.append(action)
            if not ok:
                failed.add(action)
    rest = [a for a, _ in MANUAL if a not in worked and a not in failed]
    last = [a for a, _ in MANUAL if a in failed and a not in worked]
    return worked + rest + last, failed


def run(plan):
    spent = 0
    for action in plan:
        spent += MINUTES[action]
        fixed = action == FIX
        print(f"    {action:<40} {MINUTES[action]:>3} min  {'FIXED' if fixed else 'no change'}")
        if fixed:
            return spent, action


now = INCIDENT["when"]
print(f"New incident {now:%d %b}: {INCIDENT['model']} shows {INCIDENT['error']} with {' and '.join(sorted(INCIDENT['symptoms']))}")
print()
print("Without episodic memory the technician follows the manual")
spent_a, _ = run([a for a, _ in MANUAL])
print(f"  bay 3 back in service after {spent_a} minutes")
print()
print("With episodic memory the agent recalls the closest past episodes")
for ep in sorted(EPISODES, key=lambda e: score(e, now), reverse=True):
    worked = [a for a, ok in ep["tried"] if ok]
    failed = [a for a, ok in ep["tried"] if not ok]
    print(f"  score {score(ep, now)}  {ep['when']:%d %b %Y}  {ep['model']} {ep['error']}  worked: {', '.join(worked)}  failed: {', '.join(failed) or 'none'}")
chosen = recall(EPISODES, now)
plan, skipped = plan_from(chosen)
print(f"  recalled {len(chosen)} episodes with score 6 or more")
print(f"  plan starts with: {plan[0]}  then {plan[1]}")
print(f"  moved to the end: {', '.join(sorted(skipped))} because they failed before")
spent_b, action = run(plan)
print(f"  bay 3 back in service after {spent_b} minutes")
print()
new_episode = dict(INCIDENT, tried=[(action, True)])
EPISODES.append(new_episode)
print(f"Saved episode {now:%d %b %Y}: {INCIDENT['model']} {INCIDENT['error']} fix was to {action} in {spent_b} minutes")
print(f"Episodes on record: {len(EPISODES)}")
```

### 6.2 What You Will See

Save the file as `episodic_memory.py` and run `python episodic_memory.py`.

```text
New incident 21 Nov: DX-200 shows E-47 with alarm at start and low conductivity

Without episodic memory the technician follows the manual
    reboot the machine                        15 min  no change
    recalibrate the sensors                   60 min  no change
    replace the inlet filter                  45 min  no change
    check the RO water supply                 30 min  no change
    replace the conductivity sensor cable     40 min  FIXED
  bay 3 back in service after 190 minutes

With episodic memory the agent recalls the closest past episodes
  score 8  12 Mar 2025  DX-200 E-47  worked: replace the conductivity sensor cable  failed: reboot the machine
  score 7  05 Sep 2025  DX-200 E-47  worked: replace the conductivity sensor cable  failed: reboot the machine, check the RO water supply
  score 5  02 Jul 2025  DX-300 E-47  worked: check the RO water supply  failed: none
  score 4  20 Nov 2024  DX-200 E-12  worked: replace the inlet filter  failed: none
  recalled 2 episodes with score 6 or more
  plan starts with: replace the conductivity sensor cable  then recalibrate the sensors
  moved to the end: check the RO water supply, reboot the machine because they failed before
    replace the conductivity sensor cable     40 min  FIXED
  bay 3 back in service after 40 minutes

Saved episode 21 Nov 2025: DX-200 E-47 fix was to replace the conductivity sensor cable in 40 minutes
Episodes on record: 5
```

### 6.3 How the Code Works

1. **MANUAL.** The standard repair steps in order with the minutes each one takes.
2. **EPISODES.** Four past repairs. Each has a date and model and error and symptoms and the actions tried with their results.
3. **score.** Adds points for the same model and same error and shared symptoms and a recent date.
4. **recall.** Ranks the episodes and keeps the top two that score at least six.
5. **plan_from.** Puts actions that worked first and actions that failed last. Untried manual steps go in between.
6. **run.** Tries actions in order until the fix is found and adds up the minutes.

### 6.4 Try These Changes Yourself

1. Change the model of the incident to DX-300 and see which episode is recalled now.
2. Raise the minimum score in `recall` to 9 and watch the agent fall back to the manual.
3. After the new episode is saved call `recall` again and print the scores. The 21 Nov episode should now top the list with a score of 9.

---

## 7. Common Mistakes

Episodic memory is easy to start and easy to get wrong. These mistakes are common.

### 7.1 Mistakes Teams Make

- Saving only the final fix and not the steps that failed.
- Leaving out the details that make two cases similar such as the model.
- Recalling the single closest episode and trusting it blindly.
- Recalling weak matches when no close episode exists.
- Never saving episodes from the agent's own runs.
- Copying whole work orders into the context instead of short episode records.
- Letting a recalled fix skip a safety check. Past episodes can change the order of steps but checks such as the machine self test still run before the next patient.

> **Golden Rule**
> 
> Recall only episodes that clear a minimum score. A poor match in the context is worse than none.

---

## 8. Interview Questions

These questions check whether you can make an agent learn from past cases.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is episodic memory? | Records of specific past events with their situation and actions and outcome. |
| What makes an episode useful? | Enough situation to compare and the result of every action including failures. |
| How are episodes recalled? | Score them by matching fields and shared details and recency. Keep the top few above a minimum. |
| How does it differ from semantic memory? | Episodes record what happened once. Semantic memory holds what is generally true. |
| Why recall more than one episode? | Several matches show whether a fix is reliable or a one off. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Episodic memory stores past events with situation and actions and outcome.
- Record failed actions as well as the fix.
- Score episodes by key fields and shared details and recency.
- Recall a few close matches and never a weak one.
- Save a new episode every time the agent closes a job.

### 9.2 What Comes Next

Many episodes with the same lesson can become one general fact. The next lesson **Semantic Memory** shows how an agent builds and keeps such facts.

