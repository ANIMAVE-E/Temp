# Reasoning and Decision-Making

*AI Engineer › AI Agent Development › AI Agent Architecture* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-reasoning-and-decision-making

Once the input is clean the brain has to think. Which option is best? Which rule rules out an option? Is the agent sure enough to act? This thinking is called reasoning and its result is a decision. Good reasoning is the difference between an agent that makes sensible choices and one that picks at random with confidence.

![Reasoning steps from a clean request to understanding the goal and listing options and checking hard rules and scoring what is left and making a decision with a reason](../images/aad-reasoning-and-decision-making/overview.png)

*Reasoning at a glance. Understand the goal. List the options. Remove what breaks the rules. Score the rest. Decide and explain.*

This lesson walks through each of these steps with one worked example and shows which parts belong to the LLM and which belong to plain code.

---

## 1. Understanding Agent Reasoning

Two words are often used together in this topic. It helps to separate them first.

### 1.1 What Is Reasoning?

Reasoning is the thinking an agent does before it acts. It reads the goal and the facts it has and works out what makes sense. In an LLM based agent this happens inside the model when it reads the prompt and produces a step.

### 1.2 Reasoning and Decisions

A decision is the output of reasoning. Reasoning is the path and the decision is where the path ends. A good decision always comes with its reason so that people can check it later.

> 💡 **Think of It Like This**
> 
> Think about buying a new phone in Bengaluru with a budget of ₹20,000. First you cross out every phone above the budget. You also cross out phones without 5G because you need it. That leaves maybe four phones.
> 
> Now you compare the four on camera and battery and reviews. You pick one. When your friend asks why you say it had the best battery among the 5G phones under budget.
> 
> **Crossing out phones is applying hard rules. Comparing the rest is scoring preferences. Telling your friend why is giving the reason. Agents reason in exactly the same order.**

### 1.3 What You Will Learn in This Lesson

- The steps of agent reasoning from goal to decision
- How to get an LLM to reason before it acts
- The difference between hard rules and soft preferences
- Why every decision should carry a written reason
- How to split reasoning work between the LLM and plain code

---

## 2. The Story: Choosing a Courier

Choosing a courier sounds simple until you list everything that matters. That makes it a great example of structured reasoning.

### 2.1 The Order

Meenakshi runs a furniture store in Chennai that also sells online. A customer in Coimbatore orders a sofa set weighing 25 kg. The customer will pay cash on delivery and the order must arrive within 4 days. Four courier companies are available and each has a different price and speed and weight limit.

### 2.2 How the Agent Reasoned

![Courier choice agent run that gets four quotes and rejects FlyFast and BudgetCargo and scores the other two and books RoadLink for 700 rupees with a written reason](../images/aad-reasoning-and-decision-making/courier-run.png)

*The courier agent at work. Two couriers were ruled out by hard rules. The other two were scored and the best one was booked.*

> 💡 **Step by Step**
> 
> - The agent restates the goal. 25 kg and cash on delivery and arrival within 4 days.
> - It fetches quotes from all four couriers.
> - It applies the hard rules. FlyFast cannot carry 25 kg and does not take cash. BudgetCargo needs 5 days. Both are out.
> - It scores the two remaining couriers on cost and speed and rating. RoadLink scores 0.903 and SwiftShip scores 0.841.
> - It books RoadLink for ₹700 and records why the others were not chosen.

### 2.3 Why the Written Reason Matters

A week later Meenakshi wonders why the agent did not use FlyFast which is usually the fastest. The decision record answers at once. FlyFast could not carry the weight and did not take cash. Without the written reason she would have had to dig through logs or guess.

---

## 3. How LLMs Reason

An LLM does not reason the way a calculator calculates. Knowing how it actually works helps you get better decisions from it.

### 3.1 Think Before Acting

Models make better choices when they write out their thinking before the final answer. A prompt that says *first list the options and the rules then choose* usually beats a prompt that asks for the answer straight away. Many current models are reasoning models. OpenAI o series and GPT 5 models and Claude with extended thinking and Gemini thinking models do this step internally before they answer. With them you rarely need to say *think step by step*. You still need to state the options and the rules clearly and ask for the reason in the output. **Agent Reasoning Patterns** covers patterns such as ReAct that build on this idea.

### 3.2 Ask for a Structured Decision

Ask the model to return its decision in a fixed structure with clear fields. The runtime can then read it without guessing. Most LLM APIs now offer structured output where you pass a JSON schema and the reply is guaranteed to follow it. Tool calling gives the same benefit because the arguments arrive as JSON. Here is the decision from the courier story in that form.

```json
{
  "action": "book_courier",
  "courier": "RoadLink",
  "price": 700,
  "rejected": {
    "BudgetCargo": "takes 5 days",
    "FlyFast": "cannot carry 25 kg and no cash on delivery"
  },
  "reason": "RoadLink meets every hard rule and has the best score"
}
```

### 3.3 Reasoning Is Still Prediction

Even careful reasoning from an LLM is a prediction of sensible text. It can sound logical and still be wrong. It may also make simple maths mistakes. That is why the important checks in this lesson are done in plain code.

---

## 4. Hard Rules and Soft Preferences

Most decisions mix two kinds of criteria. Treating them differently is the single most useful reasoning habit.

### 4.1 Two Kinds of Criteria

![Four couriers passing through red hard rules where failures are rejected with a reason and the rest are scored on soft preferences of cost and speed and rating to find the best option](../images/aad-reasoning-and-decision-making/rules-vs-preferences.png)

*Hard rules filter. Soft preferences score. Never mix the two.*

A **hard rule** is a must. Breaking it makes an option impossible no matter how good it is otherwise. Weight limit and cash on delivery and the deadline are hard rules. A **soft preference** is a nice to have. Lower cost and faster delivery and better ratings are preferences that can be traded against each other.

### 4.2 Filter First Then Score

Always remove options that break hard rules before scoring anything. FlyFast has the best rating of all four couriers. If you scored first it might look attractive. But it cannot carry the sofa so its rating does not matter.

### 4.3 Who Does What

![The LLM reads the context and explains while plain code checks hard rules and does the score maths and both feed a decision that is saved as a decision record](../images/aad-reasoning-and-decision-making/who-does-what.png)

*The LLM reads and explains. Plain code checks rules and does maths. Both feed one recorded decision.*

Let the LLM do what it is good at. Reading messy context and pulling out the criteria and explaining the choice in plain words. Let plain code do what it is good at. Checking hard rules exactly and doing arithmetic without mistakes.

> **Golden Rule**
> 
> Check hard rules in code and never only in the prompt. A model that forgets one rule once can book a courier that cannot carry the parcel.

---

## 5. Making Decisions Explainable

An agent that cannot explain its decisions cannot be trusted with important ones. A decision record solves that problem.

### 5.1 What to Record

| Field | Why It Matters | Courier Example |
|---|---|---|
| Action | What the agent chose to do | Book a courier |
| Choice | The option it picked | RoadLink at ₹700 |
| Rejected options | What it ruled out and why | FlyFast cannot carry 25 kg |
| Scores | How close the other options were | 0.903 against 0.841 |
| Reason | One sentence a human can read | Meets every rule and has the best score |

### 5.2 Who Uses the Record

Support teams use it to answer customer questions. Engineers use it to debug wrong choices. Managers use it to check that the agent follows business rules. The same record serves all three.

---

## 6. Build the Courier Decision in Python

Here is the courier decision as a small program. It checks hard rules first and scores the remaining couriers and returns a full decision record. In a real agent the LLM would read the order and the quotes and call this kind of function as a tool.

### 6.1 The Full Code

```python
ORDER = {"id": "KF-2207", "weight_kg": 25, "cash_on_delivery": True, "deadline_days": 4}

COURIERS = [
    {"name": "SwiftShip", "price": 900, "days": 2, "max_kg": 30, "cod": True, "rating": 4.2},
    {"name": "BudgetCargo", "price": 550, "days": 5, "max_kg": 50, "cod": True, "rating": 3.9},
    {"name": "FlyFast", "price": 1400, "days": 1, "max_kg": 20, "cod": False, "rating": 4.6},
    {"name": "RoadLink", "price": 700, "days": 3, "max_kg": 40, "cod": True, "rating": 4.5},
]

WEIGHTS = {"cost": 0.5, "speed": 0.2, "rating": 0.3}


def hard_rule_problems(order, courier):
    problems = []
    if courier["max_kg"] < order["weight_kg"]:
        problems.append(f"cannot carry {order['weight_kg']} kg")
    if order["cash_on_delivery"] and not courier["cod"]:
        problems.append("no cash on delivery")
    if courier["days"] > order["deadline_days"]:
        problems.append(f"takes {courier['days']} days")
    return problems


def score(courier, options):
    cheapest = min(c["price"] for c in options)
    fastest = min(c["days"] for c in options)
    parts = {
        "cost": cheapest / courier["price"],
        "speed": fastest / courier["days"],
        "rating": courier["rating"] / 5,
    }
    return round(sum(WEIGHTS[k] * v for k, v in parts.items()), 3)


def decide(order, couriers):
    rejected = {}
    options = []
    for courier in couriers:
        problems = hard_rule_problems(order, courier)
        if problems:
            rejected[courier["name"]] = " and ".join(problems)
        else:
            options.append(courier)
    if not options:
        return {"action": "ask_human", "reason": "No courier meets the hard rules", "rejected": rejected}
    scores = {c["name"]: score(c, options) for c in options}
    best = max(options, key=lambda c: scores[c["name"]])
    return {
        "action": "book_courier",
        "courier": best["name"],
        "price": best["price"],
        "scores": scores,
        "rejected": rejected,
        "reason": f"{best['name']} meets every hard rule and has the best score of {scores[best['name']]}",
    }


if __name__ == "__main__":
    decision = decide(ORDER, COURIERS)
    for key, value in decision.items():
        print(f"{key:8} {value}")
```

### 6.2 What You Will See

Save the file as `courier_choice.py` and run `python courier_choice.py`.

```text
action   book_courier
courier  RoadLink
price    700
scores   {'SwiftShip': 0.841, 'RoadLink': 0.903}
rejected {'BudgetCargo': 'takes 5 days', 'FlyFast': 'cannot carry 25 kg and no cash on delivery'}
reason   RoadLink meets every hard rule and has the best score of 0.903
```

### 6.3 How the Code Works

1. **hard_rule_problems.** Checks weight and cash on delivery and the deadline. It returns every problem it finds so the reason is complete.
2. **score.** Turns cost and speed and rating into numbers between 0 and 1 and adds them with the weights in `WEIGHTS`. Cost and speed are compared with the best option that survived the hard rules. So a score only means something inside one decision and cannot be compared across orders.
3. **decide.** Filters first and scores second. When nothing survives the hard rules it asks a human instead of picking the least bad option.
4. **The record.** The returned dictionary holds the action and the choice and the scores and the rejected options and the reason.

### 6.4 Try These Changes Yourself

1. Change the deadline to 2 days. Only SwiftShip passes the hard rules so it should be chosen.
2. Change the weight to 60 kg. No courier can carry it so the action should be ask_human.
3. Change the weights to cost 0.2 and speed 0.5 and rating 0.3. SwiftShip should now win with 0.908 against 0.803.

---

## 7. Common Mistakes

Reasoning mistakes are hard to spot because the output still sounds confident. Watch for these.

### 7.1 Mistakes Teams Make

- Mixing hard rules and preferences in one score so an impossible option can still win.
- Asking the LLM for a final answer without letting it think through the options first.
- Trusting the model's arithmetic for prices and totals.
- Not recording rejected options so nobody can explain why an option lost.
- Picking the least bad option when nothing meets the rules instead of asking a human.

> **Golden Rule**
> 
> When every option breaks a hard rule the right decision is to ask a human. Never let the agent bend a rule just to finish the task.

---

## 8. Interview Questions

Reasoning questions often come with a small scenario. Talk through the filter and score steps out loud.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is reasoning in an AI agent? | The thinking the agent does to work out its next step from the goal and the facts it has. |
| What is the difference between a hard rule and a soft preference? | A hard rule must be met. A preference is traded against other preferences in a score. |
| Why filter before scoring? | So an option that breaks a rule can never win just because it scores well elsewhere. |
| Why ask the LLM for a structured decision? | So the runtime can read the action and choice and reason reliably. |
| What should a decision record contain? | The action and the choice and the rejected options with reasons and the scores and a short reason. |

---

## 9. Quick Revision

Here is agent reasoning in a few lines.

### 9.1 Points to Remember

- Reasoning goes from goal to options to rules to scores to a decision.
- Models decide better when they think before they answer.
- Ask for decisions in a fixed structure.
- Filter with hard rules first and then score with preferences.
- Do rule checks and maths in plain code and let the LLM read and explain.
- Record every decision with its reason and the rejected options.

### 9.2 What Comes Next

Some goals need many decisions in a row. In the next lesson **Planning and Task Execution** you will learn how agents break a big goal into steps and carry them out.

