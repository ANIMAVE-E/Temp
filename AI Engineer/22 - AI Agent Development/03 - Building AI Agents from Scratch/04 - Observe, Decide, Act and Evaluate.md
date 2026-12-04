# Observe, Decide, Act and Evaluate

*AI Engineer › AI Agent Development › Building AI Agents from Scratch* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-observe-decide-act-and-evaluate

In earlier lessons the agent loop had three moves. It looked at the situation and chose an action and ran it. That works until an action does not do what the agent expected. A tool can say success while the real job is only half done. Good agents add a fourth move. After every action they evaluate the result against the goal before they go on.

![A cycle from observe to decide to act to evaluate. If the goal is not met the cycle goes back to observe and if it is met the agent reports to the user](../images/aad-observe-decide-act-and-evaluate/overview.png)

*Four moves in a cycle. Evaluate decides whether to go round again or to finish.*

This lesson explains each of the four moves and shows how a missing evaluate step can send a real person on a wasted trip.

---

## 1. Understanding the Four Moves

Each move has a clear job. Together they form one cycle of the agent.

- **Observe:** Gather the facts that matter right now. The goal and what has been tried and the result of the last action.
- **Decide:** Pick the next action from those facts. In a real agent this is usually the model's job.
- **Act:** Run the chosen tool and collect its result.
- **Evaluate:** Compare the result with what the goal needs. Decide whether the goal is met or another cycle is needed.

> 💡 **Think of It Like This**
> 
> Think of a farmer near Ludhiana watering a wheat field. He looks at the dry soil and decides the field needs water. He opens the gate of the irrigation channel and water starts to flow.
> 
> A careless farmer goes home at this point. A good farmer walks to the far corner of the field an hour later to see whether the water reached it. If a ridge is blocking the flow he cuts a small opening and checks again.
> 
> **Looking at the soil is observe. Choosing to water is decide. Opening the gate is act. Walking to the far corner is evaluate.**

---

## 2. A Real Story: The Refill That Was Not Ready

Pharmacy refills look simple but a wrong answer costs a patient time and sometimes their medicine.

### 2.1 The Setup

A pharmacy chain in Chandigarh runs an agent that handles monthly refills. Gurpreet Singh needs his usual diabetes medicines. That is 60 tablets of Metformin 500 mg and 30 tablets of Glimepiride 2 mg. He prefers the Sector 17 branch near his office.

### 2.2 What Went Wrong

The agent placed the refill at Sector 17. The ordering tool replied that the order was accepted. The agent took that as success and told Gurpreet his refill was ready. In fact the same reply showed Glimepiride as backordered. Gurpreet left work early and reached the store only to find half his order missing.

### 2.3 Adding the Evaluate Step

The team added an evaluate step after every action. It checks each medicine line in the result and not just the accepted flag. If anything is missing the agent cancels the half order and tries the next branch.

![Comparison of an agent that trusted the accepted flag and sent the patient to a store with a missing medicine against an agent that evaluated each line and moved the order to a branch with full stock](../images/aad-observe-decide-act-and-evaluate/refill-compare.png)

*The same tool reply. Only the second agent read it properly.*

> 💡 **Step by Step**
> 
> - Observe. Nothing has been tried yet and the goal lists two medicines.
> - Decide. Try the preferred branch Sector 17 first.
> - Act. Place the refill there. The tool says accepted.
> - Evaluate. One line is backordered so the job is unfinished. The agent cancels that order.
> - Next cycle. Observe that Sector 17 failed and decide to try Sector 22. Act and evaluate again. Every line is ready.
> - Final cycle. The goal is met so the agent tells Gurpreet to collect from Sector 22.

---

## 3. Two Levels of Evaluation

Evaluate is really two questions asked one after the other.

![A tool result is first checked for whether the action worked. If not the agent undoes or tries another way. If it worked the agent checks whether the whole goal is met and either plans the next step or finishes](../images/aad-observe-decide-act-and-evaluate/two-checks.png)

*First check the action. Then check the goal.*

Both questions use the same result but they look at different things.

| Check | The Question | In the Refill Story |
|---|---|---|
| Action check | Did this action do what we asked? | Was every medicine line marked ready? |
| Goal check | Is the whole goal now met? | Can Gurpreet collect everything from one branch? |

An action can succeed while the goal is still not met. Imagine a goal that needs medicines from two branches. The first order can be fully ready while the second is not placed yet. That is progress and not completion.

---

## 4. Ways to Evaluate

Not every result can be checked the same way. Pick the cheapest check that is reliable enough.

- **Code checks:** Best for clear facts such as a status field or a count or an amount. They are fast and exact and free.
- **Model checks:** Useful for fuzzy questions such as whether a drafted message answers the patient's question politely. They cost a model call and the judging model can also be wrong. Give it a short checklist to judge against.
- **Human checks:** Needed when a mistake would be costly. A pharmacist approving a medicine swap is an example.

> **Golden Rule**
> 
> Never treat a tool's accepted or success flag as proof that the goal is met. Check the real result against the goal itself.

---

## 5. Feeding the Verdict Back to the Model

In a model driven agent the model makes the decide move. It can only decide well if it sees the verdict. A simple way is to attach the verdict to the tool result before it goes back into the history.

```json
{
  "accepted": true,
  "branch": "Sector 17",
  "lines": {"Metformin 500 mg": "ready", "Glimepiride 2 mg": "backordered"},
  "verdict": "not_done",
  "note": "backordered Glimepiride 2 mg"
}
```

Now the model does not have to spot the problem on its own. The code has already checked the result and said so in plain words. The model can focus on what to do next such as trying another branch or asking the patient.

This split works well in practice. Code does the exact checking and the model does the flexible planning.

---

## 6. Build the Cycle in Python

Here is the refill agent with the four moves written as separate functions. The program runs once without evaluation and once with it. A simple decide function stands in for the model.

### 6.1 The Full Code

```python
BRANCH_STOCK = {
    "Sector 17": {"Metformin 500 mg": 60, "Glimepiride 2 mg": 0},
    "Sector 22": {"Metformin 500 mg": 120, "Glimepiride 2 mg": 45},
}

GOAL = {
    "patient": "Gurpreet Singh",
    "items": {"Metformin 500 mg": 60, "Glimepiride 2 mg": 30},
    "branches": ["Sector 17", "Sector 22"],
}


def place_refill(branch, items):
    stock = BRANCH_STOCK[branch]
    lines = {name: "ready" if stock.get(name, 0) >= qty else "backordered" for name, qty in items.items()}
    return {"accepted": True, "branch": branch, "lines": lines}


def cancel_refill(branch):
    return {"cancelled": True, "branch": branch}


def observe(state):
    return {"tried": list(state["tried"]), "last": state["last"]}


def decide(goal, seen):
    if seen["last"] and seen["last"]["verdict"] == "done":
        return {"type": "tell_patient"}
    remaining = [b for b in goal["branches"] if b not in seen["tried"]]
    if not remaining:
        return {"type": "ask_pharmacist"}
    return {"type": "place_refill", "branch": remaining[0]}


def evaluate(goal, result):
    missing = [name for name in goal["items"] if result["lines"].get(name) != "ready"]
    if missing:
        return {"verdict": "not_done", "note": "backordered " + " and ".join(missing)}
    return {"verdict": "done", "note": "every item is ready"}


def run_without_evaluate(goal):
    result = place_refill(goal["branches"][0], goal["items"])
    print(f"  act: place_refill at {result['branch']} -> accepted {result['accepted']}")
    return f"Your refill is ready for pickup at {result['branch']}."


def run_with_evaluate(goal, max_cycles=4):
    state = {"tried": [], "last": None}
    for cycle in range(1, max_cycles + 1):
        seen = observe(state)
        action = decide(goal, seen)
        print(f"  cycle {cycle}: observe tried {seen['tried']} -> decide {action['type']} {action.get('branch', '')}".rstrip())
        if action["type"] == "tell_patient":
            return f"Your refill is ready for pickup at {state['last']['branch']}. Every medicine is in stock."
        if action["type"] == "ask_pharmacist":
            return "Some medicines are out of stock at every branch. A pharmacist will call you today."
        result = place_refill(action["branch"], goal["items"])
        verdict = evaluate(goal, result)
        print(f"           act: place_refill at {action['branch']} -> evaluate {verdict['verdict']} ({verdict['note']})")
        if verdict["verdict"] != "done":
            cancel_refill(action["branch"])
            print(f"           act: cancel_refill at {action['branch']} so no half order is left behind")
        state["tried"].append(action["branch"])
        state["last"] = {**result, **verdict}
    return "Could not finish within the cycle limit."


if __name__ == "__main__":
    print("Without an evaluate step:")
    print("Agent:", run_without_evaluate(GOAL))
    print()
    print("With an evaluate step:")
    print("Agent:", run_with_evaluate(GOAL))
```

### 6.2 What You Will See

Save the file as `refill_agent.py` and run `python refill_agent.py`.

```text
Without an evaluate step:
  act: place_refill at Sector 17 -> accepted True
Agent: Your refill is ready for pickup at Sector 17.

With an evaluate step:
  cycle 1: observe tried [] -> decide place_refill Sector 17
           act: place_refill at Sector 17 -> evaluate not_done (backordered Glimepiride 2 mg)
           act: cancel_refill at Sector 17 so no half order is left behind
  cycle 2: observe tried ['Sector 17'] -> decide place_refill Sector 22
           act: place_refill at Sector 22 -> evaluate done (every item is ready)
  cycle 3: observe tried ['Sector 17', 'Sector 22'] -> decide tell_patient
Agent: Your refill is ready for pickup at Sector 22. Every medicine is in stock.
```

### 6.3 How the Code Works

1. **observe.** Returns what has been tried and the last result with its verdict.
2. **decide.** Picks the next branch or tells the patient or asks a pharmacist when every branch has failed.
3. **place_refill.** The action. It always says accepted but marks each medicine line as ready or backordered.
4. **evaluate.** Walks through every medicine in the goal and checks that its line in the result says ready. A medicine that is missing from the result counts as not ready too. It returns done or not done with a short note.
5. **run_with_evaluate.** Runs the cycle. A failed order is cancelled at once so no half order stays open.

### 6.4 Try These Changes Yourself

1. Set Glimepiride stock at Sector 22 to 0. The agent should try both branches and then ask a pharmacist.
2. Give Sector 17 enough Glimepiride. The goal should be met in the first cycle.
3. Add a third branch and see the decide function pick it after the first two fail.

---

## 7. Common Mistakes

Skipping or weakening the evaluate step causes most of these.

### 7.1 Mistakes Teams Make

- Treating an accepted or success flag as proof that the job is done.
- Checking only the goal and never whether each action worked.
- Leaving half finished actions in place when moving on to another option.
- Using a model call to check a fact that one line of code could check.
- Evaluating once at the end instead of after every action.

> **Golden Rule**
> 
> Evaluate after every action and not just at the end. A problem caught right after it happens is much easier to undo.

---

## 8. Interview Questions

This cycle is a favourite interview topic because it shows how agents stay grounded in real results.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What are the four moves of an agent cycle? | Observe and decide and act and evaluate. |
| Why add an evaluate step? | Because a tool can report success while the real job is still unfinished. |
| What are the two levels of evaluation? | Whether the action worked and whether the whole goal is met. |
| When should evaluation use code and not a model? | When the check is a clear fact such as a status or an amount. |
| What should happen after a failed action? | Undo any half done work and try another way or ask a human. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- The agent cycle is observe and decide and act and evaluate.
- Evaluate compares each result with the goal.
- Check the action first and then the whole goal.
- Use code for clear facts and models for fuzzy quality and humans for costly risks.
- Undo half finished work before trying another option.
- Never trust an accepted flag on its own.

### 9.2 What Comes Next

Evaluation only works when the goal is clear enough to check. In the next lesson **Defining Agent Goals** you will learn how to write goals an agent can actually measure.

